import 'dart:async';

import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('room lock and participant removal', (
    sessionBuilder,
    endpoints,
  ) {
    final room = endpoints.room;
    final poll = endpoints.poll;
    final qa = endpoints.qa;

    late String code;
    late String hostToken;
    late JoinResult ada;
    late JoinResult bob;

    setUp(() async {
      final created = await room.createRoom(sessionBuilder, 'Lock room');
      code = created.state.room.roomCode;
      hostToken = created.hostToken;
      ada = await room.joinRoom(sessionBuilder, code, 'Ada');
      bob = await room.joinRoom(sessionBuilder, code, 'Bob');
    });

    Future<PollInfo> launch() => poll.launchPoll(
      sessionBuilder,
      code,
      hostToken,
      'Lunch?',
      ['Pizza', 'Salad'],
    );

    group('room lock', () {
      test('a locked room refuses joins; members keep working', () async {
        final info = await room.setRoomLock(
          sessionBuilder,
          code,
          hostToken,
          true,
        );
        expect(info.locked, isTrue);
        await expectLater(
          room.joinRoom(sessionBuilder, code, 'Cleo'),
          throwsCp(CampusPulseErrorCode.roomLocked),
        );
        final p = await launch();
        await poll.submitVote(
          sessionBuilder,
          code,
          ada.participantToken,
          p.pollId,
          p.options.first.optionId,
        );
        final state = await room.getRoomState(
          sessionBuilder,
          code,
          ada.participantToken,
        );
        expect(
          state.room.locked,
          isTrue,
          reason: 'stored, and shown to members',
        );
        expect((await room.previewRoom(sessionBuilder, code)).locked, isTrue);

        await room.setRoomLock(sessionBuilder, code, hostToken, false);
        final cleo = await room.joinRoom(sessionBuilder, code, 'Cleo');
        expect(cleo.state.room.locked, isFalse);
      });

      test('only this room\'s host can lock; an ended room refuses', () async {
        await expectLater(
          room.setRoomLock(sessionBuilder, code, ada.participantToken, true),
          throwsCp(CampusPulseErrorCode.forbidden),
        );
        final other = await room.createRoom(sessionBuilder, 'Other');
        await expectLater(
          room.setRoomLock(sessionBuilder, code, other.hostToken, true),
          throwsCp(CampusPulseErrorCode.unauthorized),
        );
        await room.endRoom(sessionBuilder, code, hostToken);
        await expectLater(
          room.setRoomLock(sessionBuilder, code, hostToken, true),
          throwsCp(CampusPulseErrorCode.roomEnded),
        );
      });

      test('everyone gets roomUpdated once per real change', () async {
        final events = <RoomEvent>[];
        final sub = room
            .streamRoom(sessionBuilder, code, bob.participantToken)
            .listen(events.add);
        addTearDown(sub.cancel);
        await _until(() => events.isNotEmpty);
        await room.setRoomLock(sessionBuilder, code, hostToken, true);
        await room.setRoomLock(sessionBuilder, code, hostToken, true);
        await room.setRoomLock(sessionBuilder, code, hostToken, false);
        await _until(
          () =>
              events.where((e) => e.type == RoomEventType.roomUpdated).length >=
              2,
        );
        await Future<void>.delayed(const Duration(milliseconds: 100));
        final updates = events.where(
          (e) => e.type == RoomEventType.roomUpdated,
        );
        expect(updates.map((e) => e.room!.locked).toList(), [true, false]);
      });
    });

    group('remove participant', () {
      test(
        'the removed token stops working everywhere; nickname stays taken',
        () async {
          final state = await room.removeParticipant(
            sessionBuilder,
            code,
            hostToken,
            bob.participantId,
          );
          expect(state.participants.map((p) => p.nickname), ['Ada']);

          final p = await launch();
          for (final call in <Future<Object?> Function()>[
            () => room.getRoomState(sessionBuilder, code, bob.participantToken),
            () => poll.submitVote(
              sessionBuilder,
              code,
              bob.participantToken,
              p.pollId,
              p.options.first.optionId,
            ),
            () => qa.submitQuestion(
              sessionBuilder,
              code,
              bob.participantToken,
              'Hi?',
            ),
            () => room
                .streamRoom(sessionBuilder, code, bob.participantToken)
                .first,
          ]) {
            await expectLater(
              call(),
              throwsCp(CampusPulseErrorCode.participantRemoved),
            );
          }
          expect(p.eligibleCount, 1, reason: 'only Ada can vote now');
          await expectLater(
            room.joinRoom(sessionBuilder, code, 'bob'),
            throwsCp(CampusPulseErrorCode.nicknameTaken),
          );
          // Idempotent.
          await room.removeParticipant(
            sessionBuilder,
            code,
            hostToken,
            bob.participantId,
          );
        },
      );

      test(
        'earlier votes stay counted; the running poll expects one fewer only if they had not voted',
        () async {
          final cleo = await room.joinRoom(sessionBuilder, code, 'Cleo');
          final p = await launch();
          expect(p.eligibleCount, 3);
          await poll.submitVote(
            sessionBuilder,
            code,
            bob.participantToken,
            p.pollId,
            p.options.first.optionId,
          );
          // Bob voted: removing him keeps his vote and the expected count.
          var state = await room.removeParticipant(
            sessionBuilder,
            code,
            hostToken,
            bob.participantId,
          );
          expect(state.currentPoll!.eligibleCount, 3);
          expect(state.currentPollTotalVotes, 1);
          // Cleo had not voted: the poll now expects one vote fewer.
          state = await room.removeParticipant(
            sessionBuilder,
            code,
            hostToken,
            cleo.participantId,
          );
          expect(state.currentPoll!.eligibleCount, 2);
          final results = await poll.revealResults(
            sessionBuilder,
            code,
            hostToken,
            p.pollId,
          );
          expect(results.totalVotes, 1, reason: "Bob's earlier vote is kept");
        },
      );

      test(
        'only this room\'s host can remove; unknown ids are refused',
        () async {
          await expectLater(
            room.removeParticipant(
              sessionBuilder,
              code,
              ada.participantToken,
              bob.participantId,
            ),
            throwsCp(CampusPulseErrorCode.forbidden),
          );
          final other = await room.createRoom(sessionBuilder, 'Other');
          final stranger = await room.joinRoom(
            sessionBuilder,
            other.state.room.roomCode,
            'Zed',
          );
          await expectLater(
            room.removeParticipant(
              sessionBuilder,
              code,
              hostToken,
              stranger.participantId,
            ),
            throwsCp(CampusPulseErrorCode.participantNotFound),
            reason: "another room's participant cannot be removed from here",
          );
          await expectLater(
            room.removeParticipant(sessionBuilder, code, hostToken, 999999),
            throwsCp(CampusPulseErrorCode.participantNotFound),
          );
        },
      );
    });
  });

  // Real concurrency: each call in its own transaction.
  withServerpod(
    'lock and removal racing with joins and votes',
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
        'others see the removal live; the removed person\'s stream ends',
        () async {
          final room = endpoints.room;
          final created = await room.createRoom(sessionBuilder, 'Live removal');
          roomIds.add(created.state.room.roomId);
          final code = created.state.room.roomCode;
          final hostToken = created.hostToken;
          final ada = await room.joinRoom(sessionBuilder, code, 'Ada');
          final bob = await room.joinRoom(sessionBuilder, code, 'Bob');
          final adaEvents = <RoomEvent>[];
          final bobEvents = <RoomEvent>[];
          final bobDone = Completer<void>();
          final s1 = room
              .streamRoom(sessionBuilder, code, ada.participantToken)
              .listen(adaEvents.add);
          final s2 = room
              .streamRoom(sessionBuilder, code, bob.participantToken)
              .listen(bobEvents.add, onDone: bobDone.complete);
          addTearDown(s1.cancel);
          addTearDown(s2.cancel);
          await _until(() => adaEvents.isNotEmpty && bobEvents.isNotEmpty);

          await room.removeParticipant(
            sessionBuilder,
            code,
            hostToken,
            bob.participantId,
          );
          await _until(
            () => adaEvents.any(
              (e) => e.type == RoomEventType.participantRemoved,
            ),
          );
          final seen = adaEvents.firstWhere(
            (e) => e.type == RoomEventType.participantRemoved,
          );
          expect(seen.participant!.participantId, bob.participantId);
          expect(seen.participantCount, 1);
          await bobDone.future.timeout(const Duration(seconds: 5));
          expect(bobEvents.last.type, RoomEventType.participantRemoved);
        },
      );

      test(
        'a removal racing a vote: the vote is saved or refused, never half (10 rounds)',
        () async {
          for (var round = 0; round < 10; round++) {
            final created = await endpoints.room.createRoom(
              sessionBuilder,
              'R$round',
            );
            roomIds.add(created.state.room.roomId);
            final code = created.state.room.roomCode;
            final bob = await endpoints.room.joinRoom(
              sessionBuilder,
              code,
              'Bob',
            );
            final p = await endpoints.poll.launchPoll(
              sessionBuilder,
              code,
              created.hostToken,
              'Q?',
              ['A', 'B'],
            );
            var saved = false;
            final vote = endpoints.poll
                .submitVote(
                  sessionBuilder,
                  code,
                  bob.participantToken,
                  p.pollId,
                  p.options.first.optionId,
                )
                .then((_) => saved = true)
                .catchError((Object e) {
                  expect(
                    (e as CampusPulseException).code,
                    CampusPulseErrorCode.participantRemoved,
                  );
                  return false;
                });
            final removal = endpoints.room.removeParticipant(
              sessionBuilder,
              code,
              created.hostToken,
              bob.participantId,
            );
            await vote;
            final state = await removal;
            expect(state.currentPollTotalVotes, saved ? 1 : 0);
            expect(state.currentPoll!.eligibleCount, saved ? 1 : 0);
          }
        },
      );

      test(
        'joins racing a lock: after the lock commits, no join gets in (10 rounds)',
        () async {
          for (var round = 0; round < 10; round++) {
            final created = await endpoints.room.createRoom(
              sessionBuilder,
              'L$round',
            );
            roomIds.add(created.state.room.roomId);
            final code = created.state.room.roomCode;
            var joined = 0;
            final joins = [
              for (var i = 0; i < 8; i++)
                endpoints.room
                    .joinRoom(sessionBuilder, code, 'P$i')
                    .then((_) => joined++)
                    .catchError((Object e) {
                      expect(
                        (e as CampusPulseException).code,
                        CampusPulseErrorCode.roomLocked,
                      );
                      return 0;
                    }),
            ];
            await endpoints.room.setRoomLock(
              sessionBuilder,
              code,
              created.hostToken,
              true,
            );
            await expectLater(
              endpoints.room.joinRoom(sessionBuilder, code, 'Late'),
              throwsCp(CampusPulseErrorCode.roomLocked),
            );
            await Future.wait(joins);
            final state = await endpoints.room.getRoomState(
              sessionBuilder,
              code,
              created.hostToken,
            );
            expect(state.participants, hasLength(joined));
          }
        },
      );
    },
  );
}

Future<void> _until(bool Function() ok) async {
  for (var i = 0; i < 500; i++) {
    if (ok()) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('condition not reached');
}
