// Rate limits: the sliding-window counter on its own (with a fake clock),
// then wired into the real endpoints.

import 'package:campuspulse_server/src/common/rate_limit.dart';
import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart' show Session;
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  group('RateLimiter', () {
    const rule = RateRule('t', 3, Duration(seconds: 10));
    late DateTime now;
    late RateLimiter limiter;
    setUp(() {
      now = DateTime.utc(2030);
      limiter = RateLimiter(clock: () => now);
    });

    test('allows the limit, refuses the next, with the right wait', () {
      for (var i = 0; i < 3; i++) {
        expect(limiter.hit(rule, 'a'), isNull);
        now = now.add(const Duration(seconds: 1));
      }
      // Calls at 0s, 1s, 2s; now 3s: the oldest leaves the window at 10s.
      expect(limiter.hit(rule, 'a'), const Duration(seconds: 7));
    });

    test('the window slides: one slot frees as each old call ages out', () {
      for (var i = 0; i < 3; i++) {
        limiter.hit(rule, 'a');
        now = now.add(const Duration(seconds: 1));
      }
      now = DateTime.utc(2030).add(const Duration(seconds: 10));
      expect(limiter.hit(rule, 'a'), isNull, reason: 'call at 0s expired');
      expect(limiter.hit(rule, 'a'), isNotNull, reason: '1s, 2s still count');
    });

    test('a refused call is not counted', () {
      for (var i = 0; i < 3; i++) {
        limiter.hit(rule, 'a');
      }
      // Hammering at 5s is refused...
      now = now.add(const Duration(seconds: 5));
      for (var i = 0; i < 50; i++) {
        expect(limiter.hit(rule, 'a'), isNotNull);
      }
      // ...and does not push the wait back: at 10s the three calls from 0s
      // have aged out, so three new calls fit.
      now = now.add(const Duration(seconds: 5));
      for (var i = 0; i < 3; i++) {
        expect(limiter.hit(rule, 'a'), isNull, reason: 'call $i');
      }
    });

    test('keys and rules are counted apart', () {
      for (var i = 0; i < 3; i++) {
        limiter.hit(rule, 'a');
      }
      expect(limiter.hit(rule, 'a'), isNotNull);
      expect(limiter.hit(rule, 'b'), isNull);
      expect(
        limiter.hit(const RateRule('u', 3, Duration(seconds: 10)), 'a'),
        isNull,
      );
    });

    test('idle keys are pruned, so memory stays bounded', () {
      const one = RateRule('p', 1, Duration(seconds: 1));
      for (var i = 0; i < 50001; i++) {
        limiter.hit(one, 'k$i');
      }
      expect(limiter.trackedKeys, 50001);
      now = now.add(const Duration(minutes: 11));
      limiter.hit(one, 'fresh');
      expect(limiter.trackedKeys, 1);
    });
  });

  group('caller address behind proxies', () {
    String who(String header, String socket) => RateLimit.clientAddress(
      [
        for (final p in header.split(','))
          if (p.trim().isNotEmpty) p.trim(),
      ],
      socket,
    );

    test('no proxy: the socket address, whatever the header claims', () {
      expect(who('1.2.3.4', '203.0.113.7'), '203.0.113.7');
      expect(who('', '203.0.113.7'), '203.0.113.7');
    });

    test('one proxy that appends the caller', () {
      expect(who('203.0.113.7', '10.0.0.5'), '203.0.113.7');
      // With no Google front end nothing extra is skipped, so a forged
      // entry left of the caller is not picked.
      expect(who('9.9.9.9, 203.0.113.7', '10.0.0.5'), '203.0.113.7');
      expect(who('9.9.9.9, 203.0.113.7, 10.2.2.2', '10.0.0.5'), '203.0.113.7');
    });

    test('Serverpod Cloud: caller, load balancer, Google front end, hop', () {
      // The shape the deployed server logged: [public, own-front,
      // google-lb, private] with a private socket.
      expect(
        who('203.0.113.7, 34.117.25.54, 35.191.12.4, 169.254.8.1', '10.0.0.5'),
        '203.0.113.7',
      );
      // Two different callers through the same load balancer stay apart.
      expect(
        who('198.51.100.9, 34.117.25.54, 35.191.12.4, 169.254.8.1', '10.0.0.5'),
        '198.51.100.9',
      );
    });

    test('forged entries on the left are never used', () {
      expect(
        who(
          '9.9.9.9, 8.8.8.8, 203.0.113.7, 34.117.25.54, 35.191.0.1, 10.1.1.1',
          '10.0.0.5',
        ),
        '203.0.113.7',
      );
      // A forged private or front-end address changes nothing either:
      // everything the platform adds is to its right.
      expect(
        who(
          '35.191.9.9, 10.1.1.1, 203.0.113.7, 34.117.25.54, 35.191.0.1',
          '10.0.0.5',
        ),
        '203.0.113.7',
      );
    });

    test('a lone entry before a Google front end is the caller', () {
      expect(who('203.0.113.7, 35.191.12.4', '10.0.0.5'), '203.0.113.7');
    });

    test('address kinds', () {
      expect(RateLimit.addressKind('127.0.0.1'), 'private');
      expect(RateLimit.addressKind('172.20.1.1'), 'private');
      expect(RateLimit.addressKind('172.32.1.1'), 'public');
      expect(RateLimit.addressKind('100.64.0.1'), 'private');
      expect(RateLimit.addressKind('130.211.3.255'), 'google-lb');
      expect(RateLimit.addressKind('130.211.4.0'), 'public');
      expect(RateLimit.addressKind('::1'), 'private');
      expect(RateLimit.addressKind('fd00::1'), 'private');
      expect(RateLimit.addressKind('::ffff:10.0.0.1'), 'private');
      expect(RateLimit.addressKind('2001:db8::1'), 'public');
      expect(RateLimit.addressKind('not an address'), 'invalid');
    });
  });

  withServerpod('rate limits on the endpoints', (sessionBuilder, endpoints) {
    final room = endpoints.room;
    final poll = endpoints.poll;
    final qa = endpoints.qa;
    final report = endpoints.report;

    late String? Function(Session) restoreAddress;
    var address = '203.0.113.7';

    setUp(() {
      RateLimit.limiter = RateLimiter();
      final original = RateLimit.addressOf;
      restoreAddress = original;
      RateLimit.addressOf = (_) => address;
    });
    tearDown(() {
      RateLimit.addressOf = restoreAddress;
      RateLimit.limiter = RateLimiter();
    });

    test(
      'creating rooms: 10 per address, then rateLimited; others unaffected',
      () async {
        for (var i = 0; i < Limits.createRoom.limit; i++) {
          await room.createRoom(sessionBuilder, 'Room $i');
        }
        await expectLater(
          room.createRoom(sessionBuilder, 'One too many'),
          throwsCp(CampusPulseErrorCode.rateLimited),
        );
        address = '198.51.100.9';
        await room.createRoom(sessionBuilder, 'Another network');
        address = '203.0.113.7';
      },
    );

    test('the refusal says how long to wait and creates nothing', () async {
      for (var i = 0; i < Limits.createRoom.limit; i++) {
        await room.createRoom(sessionBuilder, 'Room $i');
      }
      final before = await Room.db.count(sessionBuilder.build());
      try {
        await room.createRoom(sessionBuilder, 'Blocked');
        fail('expected rateLimited');
      } on CampusPulseException catch (e) {
        expect(e.code, CampusPulseErrorCode.rateLimited);
        expect(
          e.message,
          matches(RegExp(r'^Too many requests\. Try again in \d+ seconds\.$')),
        );
      }
      expect(await Room.db.count(sessionBuilder.build()), before);
    });

    test(
      'a 300-person lecture on one address can all preview and join',
      () async {
        final created = await room.createRoom(sessionBuilder, 'Big class');
        final code = created.state.room.roomCode;
        for (var i = 0; i < 300; i++) {
          await room.previewRoom(sessionBuilder, code);
          await room.joinRoom(sessionBuilder, code, 'P$i');
        }
        final state = await room.getRoomState(
          sessionBuilder,
          code,
          created.hostToken,
        );
        expect(state.participants, hasLength(300));
        // The rest of the budget, then the next call is refused.
        for (var i = 600; i < Limits.joinRoom.limit; i++) {
          await room.previewRoom(sessionBuilder, code);
        }
        await expectLater(
          room.joinRoom(sessionBuilder, code, 'Late'),
          throwsCp(CampusPulseErrorCode.rateLimited),
        );
      },
    );

    test('answers are limited per participant, not per room', () async {
      final created = await room.createRoom(sessionBuilder, 'Votes');
      final code = created.state.room.roomCode;
      final host = created.hostToken;
      final ada = await room.joinRoom(sessionBuilder, code, 'Ada');
      final bob = await room.joinRoom(sessionBuilder, code, 'Bob');
      final p = await poll.launchPoll(sessionBuilder, code, host, 'Which?', [
        'A',
        'B',
      ]);
      final option = p.options.first.optionId;
      await poll.submitVote(
        sessionBuilder,
        code,
        ada.participantToken,
        p.pollId,
        option,
      );
      for (var i = 1; i < Limits.answer.limit; i++) {
        await expectLater(
          poll.submitVote(
            sessionBuilder,
            code,
            ada.participantToken,
            p.pollId,
            option,
          ),
          throwsCp(CampusPulseErrorCode.alreadyVoted),
        );
      }
      await expectLater(
        poll.submitVote(
          sessionBuilder,
          code,
          ada.participantToken,
          p.pollId,
          option,
        ),
        throwsCp(CampusPulseErrorCode.rateLimited),
      );
      // Bob, in the same room, is not slowed down by Ada.
      final receipt = await poll.submitVote(
        sessionBuilder,
        code,
        bob.participantToken,
        p.pollId,
        option,
      );
      expect(receipt.pollId, p.pollId);
    });

    test('questions and exports have their own limits', () async {
      final created = await room.createRoom(sessionBuilder, 'Limits');
      final code = created.state.room.roomCode;
      final host = created.hostToken;
      final ada = await room.joinRoom(sessionBuilder, code, 'Ada');
      for (var i = 0; i < Limits.question.limit; i++) {
        await qa.listQuestions(sessionBuilder, code, ada.participantToken);
        try {
          await qa.submitQuestion(
            sessionBuilder,
            code,
            ada.participantToken,
            'Question $i?',
          );
        } on CampusPulseException catch (e) {
          expect(e.code, CampusPulseErrorCode.tooManyPending);
        }
      }
      await expectLater(
        qa.submitQuestion(sessionBuilder, code, ada.participantToken, 'More?'),
        throwsCp(CampusPulseErrorCode.rateLimited),
      );
      for (var i = 0; i < Limits.report.limit; i++) {
        await report.getAnalytics(sessionBuilder, code, host);
      }
      await expectLater(
        report.exportAnswersCsv(sessionBuilder, code, host),
        throwsCp(CampusPulseErrorCode.rateLimited),
      );
      // Host actions are a separate budget from reports.
      await room.setRoomLock(sessionBuilder, code, host, true);
    });

    test(
      'random tokens cannot dodge limits: the address ceiling applies',
      () async {
        final created = await room.createRoom(sessionBuilder, 'Guess');
        final code = created.state.room.roomCode;
        RateLimit.limiter = RateLimiter();
        for (var i = 0; i < Limits.perAddress.limit; i++) {
          try {
            await room.getRoomState(sessionBuilder, code, 'guess-$i');
          } on CampusPulseException catch (e) {
            expect(e.code, CampusPulseErrorCode.unauthorized);
          }
        }
        await expectLater(
          room.getRoomState(sessionBuilder, code, 'guess-final'),
          throwsCp(CampusPulseErrorCode.rateLimited),
        );
      },
    );
  });
}
