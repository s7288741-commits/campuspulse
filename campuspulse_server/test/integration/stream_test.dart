import 'dart:async';
import 'dart:convert';

import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

/// Listens to a room stream and records everything it delivers.
class Recorder {
  Recorder(Stream<RoomEvent> stream) {
    _sub = stream.listen(
      events.add,
      onError: (Object e) => errors.add(e),
      onDone: () => done = true,
    );
  }

  late final StreamSubscription<RoomEvent> _sub;
  final events = <RoomEvent>[];
  final errors = <Object>[];
  var done = false;

  List<RoomEventType> get types => [for (final e in events) e.type];

  /// Waits (max 5 s) until an event matching [test] has arrived.
  Future<RoomEvent> next(
    RoomEventType type, [
    bool Function(RoomEvent)? test,
  ]) => _until(() {
    for (final e in events) {
      if (e.type == type && (test == null || test(e))) return e;
    }
    return null;
  }, 'a $type event (got $types, errors $errors)');

  Future<void> closed() =>
      _until(() => done ? true : null, 'the stream to close (got $types)');

  Future<Object> failed() => _until(
    () => errors.isEmpty ? null : errors.first,
    'an error (got $types)',
  );

  Future<T> _until<T>(T? Function() check, String what) async {
    final deadline = DateTime.now().add(const Duration(seconds: 5));
    while (true) {
      final value = check();
      if (value != null) return value;
      if (DateTime.now().isAfter(deadline)) fail('Timed out waiting for $what');
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  Future<void> cancel() => _sub.cancel();
}

void main() {
  withServerpod('room.streamRoom', (sessionBuilder, endpoints) {
    final room = endpoints.room;
    final poll = endpoints.poll;
    final recorders = <Recorder>[];

    late String code;
    late String hostToken;
    late int roomId;
    late JoinResult ada;
    late JoinResult bob;

    setUp(() async {
      final created = await room.createRoom(sessionBuilder, 'Live room');
      code = created.state.room.roomCode;
      hostToken = created.hostToken;
      roomId = created.state.room.roomId;
      ada = await room.joinRoom(sessionBuilder, code, 'Ada');
      bob = await room.joinRoom(sessionBuilder, code, 'Bob');
    });

    tearDown(() async {
      for (final r in recorders) {
        await r.cancel();
      }
      recorders.clear();
    });

    Recorder listen(String token, {String? roomCode}) {
      final r = Recorder(
        room.streamRoom(sessionBuilder, roomCode ?? code, token),
      );
      recorders.add(r);
      return r;
    }

    /// Opens a stream and waits for its snapshot, so it is subscribed.
    Future<Recorder> connect(String token, {String? roomCode}) async {
      final r = listen(token, roomCode: roomCode);
      await r.next(RoomEventType.snapshot);
      return r;
    }

    /// A public event used as a barrier: once a subscriber has received it,
    /// every earlier event meant for that subscriber has been delivered too
    /// (events of one channel arrive in order).
    var barriers = 0;
    Future<void> barrier(List<Recorder> rs, {String? roomCode}) async {
      final name = 'Barrier${barriers++}';
      await room.joinRoom(sessionBuilder, roomCode ?? code, name);
      for (final r in rs) {
        await r.next(
          RoomEventType.participantJoined,
          (e) => e.participant!.nickname == name,
        );
      }
    }

    /// No credential may ever appear in any delivered event.
    void expectNoTokens(Recorder r) {
      final json = jsonEncode([for (final e in r.events) e.toJson()]);
      for (final t in [hostToken, ada.participantToken, bob.participantToken]) {
        expect(json.contains(t), isFalse, reason: 'a token leaked in an event');
      }
      expect(json.contains('tokenHash'), isFalse);
    }

    group('authentication (before any data is sent)', () {
      test('a wrong token gets unauthorized and no events', () async {
        final r = listen('x' * 43);
        expect(
          await r.failed(),
          isA<CampusPulseException>().having(
            (e) => e.code,
            'code',
            CampusPulseErrorCode.unauthorized,
          ),
        );
        expect(r.events, isEmpty);
      });

      test('an unknown room code gets roomNotFound', () async {
        final r = listen(hostToken, roomCode: 'ZZZZZZ');
        expect(
          (await r.failed() as CampusPulseException).code,
          CampusPulseErrorCode.roomNotFound,
        );
        expect(r.events, isEmpty);
      });

      test('a valid token of another room is rejected', () async {
        final other = await room.createRoom(sessionBuilder, 'Other');
        final r = listen(other.hostToken);
        expect(
          (await r.failed() as CampusPulseException).code,
          CampusPulseErrorCode.unauthorized,
        );
        expect(r.events, isEmpty);
      });
    });

    group('snapshot', () {
      test('first event: host sees drafts, participant does not', () async {
        await poll.createPoll(sessionBuilder, code, hostToken, 'Draft?', [
          'A',
          'B',
        ]);

        final host = await connect(hostToken);
        final part = await connect(ada.participantToken);

        final hs = host.events.first;
        expect(hs.type, RoomEventType.snapshot);
        expect(hs.roomId, roomId);
        expect(hs.state!.viewerRole, ViewerRole.host);
        expect(hs.state!.polls!.single.question, 'Draft?');
        expect(hs.state!.participants.length, 2);

        final ps = part.events.first;
        expect(ps.type, RoomEventType.snapshot);
        expect(ps.state!.viewerRole, ViewerRole.participant);
        expect(ps.state!.viewerParticipantId, ada.participantId);
        expect(ps.state!.polls, isNull);
        expect(ps.state!.currentPoll, isNull);
        expectNoTokens(host);
        expectNoTokens(part);
      });
    });

    group('live events', () {
      test(
        'participantJoined reaches host and participants with the count',
        () async {
          final host = await connect(hostToken);
          final part = await connect(ada.participantToken);
          final cy = await room.joinRoom(sessionBuilder, code, 'Cy');

          for (final r in [host, part]) {
            final e = await r.next(RoomEventType.participantJoined);
            expect(e.participant!.participantId, cy.participantId);
            expect(e.participant!.nickname, 'Cy');
            expect(e.participantCount, 3);
          }
          expectNoTokens(host);
          expectNoTokens(part);
        },
      );

      test('pollCreated (a draft) goes to the host only', () async {
        final host = await connect(hostToken);
        final part = await connect(ada.participantToken);

        final draft = await poll.createPoll(
          sessionBuilder,
          code,
          hostToken,
          'Secret draft?',
          ['A', 'B'],
        );
        final e = await host.next(RoomEventType.pollCreated);
        expect(e.poll!.pollId, draft.pollId);
        expect(e.poll!.status, PollStatus.draft);

        await barrier([host, part]);
        expect(part.types, isNot(contains(RoomEventType.pollCreated)));
        expect(
          jsonEncode([for (final e in part.events) e.toJson()]),
          isNot(contains('Secret draft?')),
        );
      });

      test('pollStarted reaches everyone with the options', () async {
        final draft = await poll.createPoll(
          sessionBuilder,
          code,
          hostToken,
          'Lunch?',
          ['Pizza', 'Salad'],
        );
        final host = await connect(hostToken);
        final part = await connect(ada.participantToken);
        await poll.startPoll(sessionBuilder, code, hostToken, draft.pollId);

        for (final r in [host, part]) {
          final e = await r.next(RoomEventType.pollStarted);
          expect(e.poll!.status, PollStatus.active);
          expect(
            [for (final o in e.poll!.options) o.optionText],
            [
              'Pizza',
              'Salad',
            ],
          );
          expect(e.totalVotes, 0);
        }
      });

      test(
        'votes: host gets live per-option counts, participants only the total',
        () async {
          final draft = await poll.createPoll(
            sessionBuilder,
            code,
            hostToken,
            'Lunch?',
            ['Pizza', 'Salad'],
          );
          final p = await poll.startPoll(
            sessionBuilder,
            code,
            hostToken,
            draft.pollId,
          );
          final host = await connect(hostToken);
          final part = await connect(bob.participantToken);

          await poll.submitVote(
            sessionBuilder,
            code,
            ada.participantToken,
            p.pollId,
            p.options[1].optionId,
          );

          final he = await host.next(RoomEventType.voteCountChanged);
          expect(he.totalVotes, 1);
          expect([for (final o in he.results!.options) o.votes], [0, 1]);

          final pe = await part.next(RoomEventType.voteCountChanged);
          expect(pe.pollId, p.pollId);
          expect(pe.totalVotes, 1);
          expect(pe.results, isNull, reason: 'counts hidden before reveal');
          // Nobody learns who voted for what.
          expect(pe.participant, isNull);
          expect(he.participant, isNull);
          expectNoTokens(host);
          expectNoTokens(part);
        },
      );

      test('a rejected vote announces nothing', () async {
        final draft = await poll.createPoll(
          sessionBuilder,
          code,
          hostToken,
          'Q?',
          ['A', 'B'],
        );
        final p = await poll.startPoll(
          sessionBuilder,
          code,
          hostToken,
          draft.pollId,
        );
        await poll.submitVote(
          sessionBuilder,
          code,
          ada.participantToken,
          p.pollId,
          p.options[0].optionId,
        );
        final host = await connect(hostToken);

        await expectLater(
          poll.submitVote(
            sessionBuilder,
            code,
            ada.participantToken,
            p.pollId,
            p.options[1].optionId,
          ),
          throwsCp(CampusPulseErrorCode.alreadyVoted),
        );
        await barrier([host]);
        expect(host.types, isNot(contains(RoomEventType.voteCountChanged)));
      });

      test('resultsRevealed: everyone gets the same final results', () async {
        final draft = await poll.createPoll(
          sessionBuilder,
          code,
          hostToken,
          'Q?',
          ['A', 'B'],
        );
        final p = await poll.startPoll(
          sessionBuilder,
          code,
          hostToken,
          draft.pollId,
        );
        await poll.submitVote(
          sessionBuilder,
          code,
          ada.participantToken,
          p.pollId,
          p.options[0].optionId,
        );
        final host = await connect(hostToken);
        final part = await connect(bob.participantToken);

        final returned = await poll.revealResults(
          sessionBuilder,
          code,
          hostToken,
          p.pollId,
        );
        for (final r in [host, part]) {
          final e = await r.next(RoomEventType.resultsRevealed);
          expect(e.poll!.status, PollStatus.revealed);
          expect(e.totalVotes, 1);
          expect(e.results!.toJson(), returned.toJson());
        }
      });

      test('events of room A never reach a stream of room B', () async {
        final other = await room.createRoom(sessionBuilder, 'Room B');
        final otherCode = other.state.room.roomCode;
        final b = await connect(other.hostToken, roomCode: otherCode);

        final draft = await poll.createPoll(
          sessionBuilder,
          code,
          hostToken,
          'A only',
          ['A', 'B'],
        );
        await poll.startPoll(sessionBuilder, code, hostToken, draft.pollId);
        await room.joinRoom(sessionBuilder, code, 'Dee');

        await barrier([b], roomCode: otherCode);
        for (final e in b.events) {
          expect(e.roomId, other.state.room.roomId);
        }
        expect(b.types, [
          RoomEventType.snapshot,
          RoomEventType.participantJoined,
        ]);
      });
    });

    group('end and reconnect', () {
      test('roomEnded reaches everyone and closes their streams', () async {
        final host = await connect(hostToken);
        final part = await connect(ada.participantToken);
        await room.endRoom(sessionBuilder, code, hostToken);

        for (final r in [host, part]) {
          final e = await r.next(RoomEventType.roomEnded);
          expect(e.room!.status, RoomStatus.ended);
          await r.closed();
        }
      });

      test('a stream of an ended room sends the snapshot and closes', () async {
        await room.endRoom(sessionBuilder, code, hostToken);
        final r = listen(ada.participantToken);
        await r.closed();
        expect(r.types, [RoomEventType.snapshot]);
        expect(r.events.single.state!.room.status, RoomStatus.ended);
      });

      test(
        'a client that disconnects is released at once, not after a timeout',
        () async {
          // Regression: with `await for` the server kept waiting for the
          // room's next event, and Serverpod forced the close after 6 s.
          final r = await connect(ada.participantToken);
          // Let the server reach the "waiting for live events" stage.
          await Future<void>.delayed(const Duration(milliseconds: 300));

          final watch = Stopwatch()..start();
          await r.cancel();
          expect(watch.elapsed, lessThan(const Duration(seconds: 2)));

          // Others in the room keep working normally.
          final host = await connect(hostToken);
          await barrier([host]);
        },
      );

      test('reconnecting: the new snapshot contains what was missed', () async {
        final first = await connect(ada.participantToken);
        await first.cancel();

        final draft = await poll.createPoll(
          sessionBuilder,
          code,
          hostToken,
          'Missed?',
          ['Yes', 'No'],
        );
        final p = await poll.startPoll(
          sessionBuilder,
          code,
          hostToken,
          draft.pollId,
        );
        await poll.submitVote(
          sessionBuilder,
          code,
          bob.participantToken,
          p.pollId,
          p.options[0].optionId,
        );

        final again = await connect(ada.participantToken);
        final s = again.events.first.state!;
        expect(s.currentPoll!.question, 'Missed?');
        expect(s.currentPoll!.status, PollStatus.active);
        expect(s.currentPollTotalVotes, 1);
        expect(s.currentPollResults, isNull);
      });
    });
  });
}
