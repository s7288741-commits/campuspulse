import 'dart:async';

import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('launchPoll, endPoll and poll timers', (
    sessionBuilder,
    endpoints,
  ) {
    final room = endpoints.room;
    final poll = endpoints.poll;

    late String code;
    late String hostToken;
    late int roomId;
    late JoinResult ada;
    late JoinResult bob;

    setUp(() async {
      final created = await room.createRoom(sessionBuilder, 'Timer room');
      code = created.state.room.roomCode;
      hostToken = created.hostToken;
      roomId = created.state.room.roomId;
      ada = await room.joinRoom(sessionBuilder, code, 'Ada');
      bob = await room.joinRoom(sessionBuilder, code, 'Bob');
    });

    Future<PollInfo> launch({int? seconds, String q = 'Lunch?'}) =>
        poll.launchPoll(
          sessionBuilder,
          code,
          hostToken,
          q,
          ['Pizza', 'Salad'],
          durationSeconds: seconds,
        );
    Future<VoteReceipt> vote(JoinResult who, PollInfo p, [int i = 0]) =>
        poll.submitVote(
          sessionBuilder,
          code,
          who.participantToken,
          p.pollId,
          p.options[i].optionId,
        );
    Future<Poll> row(int pollId) async =>
        (await Poll.db.findById(sessionBuilder.build(), pollId))!;
    Future<RoomState> stateFor(String token) =>
        room.getRoomState(sessionBuilder, code, token);

    group('launchPoll', () {
      test('creates and starts in one step; untimed by default', () async {
        final p = await launch();
        expect(p.status, PollStatus.active);
        expect(p.timer, isNull);
        expect(p.eligibleCount, 2, reason: 'Ada and Bob were in the room');
        expect([for (final o in p.options) o.optionText], ['Pizza', 'Salad']);

        final s = await stateFor(ada.participantToken);
        expect(s.room.status, RoomStatus.live);
        expect(s.currentPoll!.pollId, p.pollId);
      });

      test('with a timer: end time and server clock are sent', () async {
        final before = DateTime.now().toUtc();
        final p = await launch(seconds: 60);
        final t = p.timer!;
        expect(t.durationMs, 60000);
        expect(t.pausedRemainingMs, isNull);
        expect(t.serverNow.isBefore(before), isFalse);
        expect(
          t.endsAt!.difference(t.serverNow).inSeconds,
          inInclusiveRange(59, 60),
        );
      });

      test('an invalid duration saves nothing', () async {
        for (final bad in [5, 3601]) {
          await expectLater(
            launch(seconds: bad),
            throwsCp(CampusPulseErrorCode.invalidInput),
          );
        }
        final count = await Poll.db.count(
          sessionBuilder.build(),
          where: (t) => t.roomId.equals(roomId),
        );
        expect(count, 0);
      });

      test('closes the running poll first (not revealed)', () async {
        final first = await launch(q: 'First?');
        final second = await launch(q: 'Second?');
        expect((await row(first.pollId)).status, PollStatus.closed);
        expect((await row(first.pollId)).revealedAt, isNull);
        expect(second.status, PollStatus.active);
        await expectLater(
          vote(ada, first),
          throwsCp(CampusPulseErrorCode.votingClosed),
        );
      });

      test('a participant cannot launch; an ended room refuses', () async {
        await expectLater(
          poll.launchPoll(
            sessionBuilder,
            code,
            ada.participantToken,
            'Q?',
            ['A', 'B'],
          ),
          throwsCp(CampusPulseErrorCode.forbidden),
        );
        await room.endRoom(sessionBuilder, code, hostToken);
        await expectLater(launch(), throwsCp(CampusPulseErrorCode.roomEnded));
      });
    });

    group('timer expiry (the server owns it)', () {
      test(
        'a vote after the end time is refused, before any close runs',
        () async {
          final p = await launch(seconds: 30);
          await vote(ada, p);
          await expireTimer(sessionBuilder.build(), p.pollId);

          await expectLater(
            vote(bob, p),
            throwsCp(CampusPulseErrorCode.votingClosed),
          );
          // Still `active` in the row; everyone is already shown `closed`.
          expect((await row(p.pollId)).status, PollStatus.active);
          final s = await stateFor(bob.participantToken);
          expect(s.currentPoll!.status, PollStatus.closed);
          expect(s.currentPoll!.closedAt, (await row(p.pollId)).timerEndsAt);
          expect(s.currentPollResults, isNull, reason: 'closed, not revealed');
        },
      );

      test('the scheduled close writes closed at the timer end', () async {
        final p = await launch(seconds: 30);
        await expireTimer(sessionBuilder.build(), p.pollId);
        await endpoints.futureCalls.pollExpiryCall.closeIfExpired(
          sessionBuilder,
          p.pollId,
        );
        final r = await row(p.pollId);
        expect(r.status, PollStatus.closed);
        expect(r.closedAt, r.timerEndsAt);
      });

      test('a stale scheduled close does nothing', () async {
        final running = await launch(seconds: 30);
        await endpoints.futureCalls.pollExpiryCall.closeIfExpired(
          sessionBuilder,
          running.pollId,
        );
        expect((await row(running.pollId)).status, PollStatus.active);

        await poll.pauseTimer(sessionBuilder, code, hostToken, running.pollId);
        await endpoints.futureCalls.pollExpiryCall.closeIfExpired(
          sessionBuilder,
          running.pollId,
        );
        expect((await row(running.pollId)).status, PollStatus.active);

        await endpoints.futureCalls.pollExpiryCall.closeIfExpired(
          sessionBuilder,
          999999,
        );
      });

      test(
        'an expired poll can still be revealed; results are final',
        () async {
          final p = await launch(seconds: 30);
          await vote(ada, p, 1);
          await expireTimer(sessionBuilder.build(), p.pollId);
          final r = await poll.revealResults(
            sessionBuilder,
            code,
            hostToken,
            p.pollId,
          );
          expect(r.totalVotes, 1);
          final saved = await row(p.pollId);
          expect(saved.status, PollStatus.revealed);
          expect(saved.closedAt, saved.timerEndsAt);
        },
      );
    });

    group('pause, resume, add timer', () {
      test('pause stops voting; resume continues with the time left', () async {
        final p = await launch(seconds: 60);
        final paused = await poll.pauseTimer(
          sessionBuilder,
          code,
          hostToken,
          p.pollId,
        );
        expect(paused.timer!.endsAt, isNull);
        expect(paused.timer!.pausedRemainingMs, inInclusiveRange(55000, 60000));
        await expectLater(
          vote(ada, p),
          throwsCp(CampusPulseErrorCode.votingPaused),
        );

        final resumed = await poll.resumeTimer(
          sessionBuilder,
          code,
          hostToken,
          p.pollId,
        );
        final t = resumed.timer!;
        expect(t.pausedRemainingMs, isNull);
        expect(
          t.endsAt!.difference(t.serverNow).inMilliseconds,
          inInclusiveRange(
            paused.timer!.pausedRemainingMs! - 1000,
            paused.timer!.pausedRemainingMs!,
          ),
        );
        expect((await vote(ada, p)).totalVotes, 1);
      });

      test('wrong-state timer changes are invalidPollTransition', () async {
        final untimed = await launch();
        Future<void> expectTransition(Future<Object?> f) => expectLater(
          f,
          throwsCp(CampusPulseErrorCode.invalidPollTransition),
        );

        await expectTransition(
          poll.pauseTimer(sessionBuilder, code, hostToken, untimed.pollId),
        );
        await expectTransition(
          poll.resumeTimer(sessionBuilder, code, hostToken, untimed.pollId),
        );

        final timed = await launch(seconds: 60);
        await poll.pauseTimer(sessionBuilder, code, hostToken, timed.pollId);
        await expectTransition(
          poll.pauseTimer(sessionBuilder, code, hostToken, timed.pollId),
        );
        await expectTransition(
          poll.startTimer(sessionBuilder, code, hostToken, timed.pollId, 30),
        );

        // A closed poll's timer cannot be touched.
        await poll.endPoll(sessionBuilder, code, hostToken, timed.pollId);
        await expectTransition(
          poll.resumeTimer(sessionBuilder, code, hostToken, timed.pollId),
        );
      });

      test('startTimer adds a timer to an untimed running poll', () async {
        final p = await launch();
        await expectLater(
          poll.startTimer(sessionBuilder, code, hostToken, p.pollId, 9),
          throwsCp(CampusPulseErrorCode.invalidInput),
        );
        final timed = await poll.startTimer(
          sessionBuilder,
          code,
          hostToken,
          p.pollId,
          45,
        );
        expect(timed.timer!.durationMs, 45000);
        expect(timed.timer!.endsAt, isNotNull);
      });

      test('participants cannot change timers or end polls', () async {
        final p = await launch(seconds: 60);
        final t = ada.participantToken;
        for (final call in <Future<Object?> Function()>[
          () => poll.pauseTimer(sessionBuilder, code, t, p.pollId),
          () => poll.resumeTimer(sessionBuilder, code, t, p.pollId),
          () => poll.startTimer(sessionBuilder, code, t, p.pollId, 30),
          () => poll.endPoll(sessionBuilder, code, t, p.pollId),
        ]) {
          await expectLater(call(), throwsCp(CampusPulseErrorCode.forbidden));
        }
        expect((await row(p.pollId)).timerPausedRemainingMs, isNull);
      });

      test("cross-room: another room's host cannot touch this poll", () async {
        final p = await launch(seconds: 60);
        final other = await room.createRoom(sessionBuilder, 'Other');
        await expectLater(
          poll.pauseTimer(
            sessionBuilder,
            other.state.room.roomCode,
            other.hostToken,
            p.pollId,
          ),
          throwsCp(CampusPulseErrorCode.pollNotFound),
        );
      });
    });

    group('endPoll', () {
      test('closes voting without revealing', () async {
        final p = await launch();
        await vote(ada, p);
        final closed = await poll.endPoll(
          sessionBuilder,
          code,
          hostToken,
          p.pollId,
        );
        expect(closed.status, PollStatus.closed);
        expect(closed.closedAt, isNotNull);
        await expectLater(
          vote(bob, p),
          throwsCp(CampusPulseErrorCode.votingClosed),
        );

        expect(
          (await stateFor(bob.participantToken)).currentPollResults,
          isNull,
        );
        final host = await stateFor(hostToken);
        expect(host.currentPollResults!.totalVotes, 1);

        final r = await poll.revealResults(
          sessionBuilder,
          code,
          hostToken,
          p.pollId,
        );
        expect(r.totalVotes, 1);
        expect(
          (await stateFor(bob.participantToken)).currentPollResults!.totalVotes,
          1,
        );
      });

      test('ending twice returns the same closed poll', () async {
        final p = await launch();
        final first = await poll.endPoll(
          sessionBuilder,
          code,
          hostToken,
          p.pollId,
        );
        final again = await poll.endPoll(
          sessionBuilder,
          code,
          hostToken,
          p.pollId,
        );
        expect(again.status, PollStatus.closed);
        expect(again.closedAt, first.closedAt);
      });

      test('a draft or revealed poll cannot be ended', () async {
        final d = await poll.createPoll(
          sessionBuilder,
          code,
          hostToken,
          'Draft?',
          ['A', 'B'],
        );
        await expectLater(
          poll.endPoll(sessionBuilder, code, hostToken, d.pollId),
          throwsCp(CampusPulseErrorCode.invalidPollTransition),
        );
        final p = await launch();
        await poll.revealResults(sessionBuilder, code, hostToken, p.pollId);
        await expectLater(
          poll.endPoll(sessionBuilder, code, hostToken, p.pollId),
          throwsCp(CampusPulseErrorCode.invalidPollTransition),
        );
      });
    });

    group('stream events', () {
      test('timer changes and closes reach participants live', () async {
        final events = <RoomEvent>[];
        final sub = room
            .streamRoom(sessionBuilder, code, ada.participantToken)
            .listen(events.add);
        addTearDown(sub.cancel);
        Future<RoomEvent> next(RoomEventType type, [int nth = 1]) async {
          for (var i = 0; i < 500; i++) {
            final found = events.where((e) => e.type == type).toList();
            if (found.length >= nth) return found[nth - 1];
            await Future<void>.delayed(const Duration(milliseconds: 10));
          }
          fail('no $type (got ${events.map((e) => e.type).toList()})');
        }

        await next(RoomEventType.snapshot);
        final first = await launch(seconds: 60);
        await poll.pauseTimer(sessionBuilder, code, hostToken, first.pollId);
        final paused = await next(RoomEventType.pollTimerChanged);
        expect(paused.poll!.timer!.endsAt, isNull);
        expect(paused.poll!.timer!.pausedRemainingMs, isNotNull);

        // Launching a second poll: pollClosed for the first, then pollStarted.
        final second = await launch(seconds: 30, q: 'Second?');
        final closedEvent = await next(RoomEventType.pollClosed);
        expect(closedEvent.pollId, first.pollId);
        final started = await next(RoomEventType.pollStarted, 2);
        expect(started.pollId, second.pollId);
        expect(
          events.indexOf(closedEvent),
          lessThan(events.indexOf(started)),
          reason: 'clients see the old poll close before the new one starts',
        );

        // Expiry closes it for everyone.
        await expireTimer(sessionBuilder.build(), second.pollId);
        await endpoints.futureCalls.pollExpiryCall.closeIfExpired(
          sessionBuilder,
          second.pollId,
        );
        final expired = await next(RoomEventType.pollClosed, 2);
        expect(expired.pollId, second.pollId);
        expect(expired.poll!.status, PollStatus.closed);
        expect(expired.results, isNull);
      });
    });
  });

  // Real concurrency: votes racing with endPoll, each in its own transaction.
  withServerpod(
    'endPoll racing with votes',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      final roomIds = <int>[];
      tearDown(() async {
        await Room.db.deleteWhere(
          sessionBuilder.build(),
          where: (t) => t.id.inSet(roomIds.toSet()),
        );
        roomIds.clear();
      });

      test(
        'every vote is either saved before the close or refused (10 rounds)',
        () async {
          for (var round = 0; round < 10; round++) {
            final created = await endpoints.room.createRoom(
              sessionBuilder,
              'Race $round',
            );
            roomIds.add(created.state.room.roomId);
            final code = created.state.room.roomCode;
            final voters = [
              for (var i = 0; i < 12; i++)
                await endpoints.room.joinRoom(sessionBuilder, code, 'P$i'),
            ];
            final p = await endpoints.poll.launchPoll(
              sessionBuilder,
              code,
              created.hostToken,
              'Race?',
              ['A', 'B'],
            );

            var accepted = 0;
            var refused = 0;
            final votes = [
              for (var i = 0; i < voters.length; i++)
                endpoints.poll
                    .submitVote(
                      sessionBuilder,
                      code,
                      voters[i].participantToken,
                      p.pollId,
                      p.options[i % 2].optionId,
                    )
                    .then((_) => accepted++)
                    .catchError((Object e) {
                      expect(
                        (e as CampusPulseException).code,
                        CampusPulseErrorCode.votingClosed,
                      );
                      refused++;
                      return 0;
                    }),
            ];
            final closing = endpoints.poll.endPoll(
              sessionBuilder,
              code,
              created.hostToken,
              p.pollId,
            );
            await Future.wait(votes);
            await closing;
            final countAtClose = (await endpoints.room.getRoomState(
              sessionBuilder,
              code,
              created.hostToken,
            )).currentPollResults!.totalVotes;

            final saved = await Vote.db.count(
              sessionBuilder.build(),
              where: (t) => t.pollId.equals(p.pollId),
            );
            expect(accepted + refused, voters.length);
            expect(saved, accepted, reason: 'round $round');
            expect(countAtClose, saved, reason: 'round $round');

            // The real guarantee: no vote was saved after voting closed.
            final closedAt = (await Poll.db.findById(
              sessionBuilder.build(),
              p.pollId,
            ))!.closedAt!;
            final rows = await Vote.db.find(
              sessionBuilder.build(),
              where: (t) => t.pollId.equals(p.pollId),
            );
            for (final v in rows) {
              expect(
                v.createdAt.isAfter(closedAt),
                isFalse,
                reason:
                    'round $round: vote at ${v.createdAt}, closed $closedAt',
              );
            }
          }
        },
      );
    },
  );
}
