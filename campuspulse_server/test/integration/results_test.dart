import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('poll.revealResults, room.endRoom and result visibility', (
    sessionBuilder,
    endpoints,
  ) {
    final room = endpoints.room;
    final poll = endpoints.poll;

    late String code;
    late String hostToken;
    late JoinResult ada;
    late JoinResult bob;
    late JoinResult cy;
    late PollInfo active;

    setUp(() async {
      final created = await room.createRoom(sessionBuilder, 'Results room');
      code = created.state.room.roomCode;
      hostToken = created.hostToken;
      ada = await room.joinRoom(sessionBuilder, code, 'Ada');
      bob = await room.joinRoom(sessionBuilder, code, 'Bob');
      cy = await room.joinRoom(sessionBuilder, code, 'Cy');
      final p = await poll.createPoll(
        sessionBuilder,
        code,
        hostToken,
        'Best day?',
        ['Mon', 'Wed', 'Fri'],
      );
      active = await poll.startPoll(sessionBuilder, code, hostToken, p.pollId);
    });

    Future<VoteReceipt> vote(JoinResult who, int i) => poll.submitVote(
      sessionBuilder,
      code,
      who.participantToken,
      active.pollId,
      active.options[i].optionId,
    );
    Future<PollResults> reveal({String? token, int? pollId}) =>
        poll.revealResults(
          sessionBuilder,
          code,
          token ?? hostToken,
          pollId ?? active.pollId,
        );

    group('revealResults', () {
      test('returns counts from the vote table, in display order', () async {
        await vote(ada, 2);
        await vote(bob, 2);
        await vote(cy, 0);
        final r = await reveal();

        expect(r.pollId, active.pollId);
        expect(r.totalVotes, 3);
        expect(
          [for (final o in r.options) o.optionText],
          ['Mon', 'Wed', 'Fri'],
        );
        expect([for (final o in r.options) o.votes], [1, 0, 2]);
        expect([for (final o in r.options) o.percentage], [33.3, 0.0, 66.7]);
      });

      test('with zero votes: total 0 and every percentage 0.0', () async {
        final r = await reveal();
        expect(r.totalVotes, 0);
        expect([for (final o in r.options) o.votes], [0, 0, 0]);
        expect([for (final o in r.options) o.percentage], [0.0, 0.0, 0.0]);
      });

      test('marks the poll revealed and closes voting', () async {
        await vote(ada, 0);
        await reveal();

        final row = await Poll.db.findById(
          sessionBuilder.build(),
          active.pollId,
        );
        expect(row!.status, PollStatus.revealed);
        expect(row.revealedAt, isNotNull);

        await expectLater(
          vote(bob, 1),
          throwsCp(CampusPulseErrorCode.pollNotActive),
        );
        expect(
          await Vote.db.count(
            sessionBuilder.build(),
            where: (t) => t.pollId.equals(active.pollId),
          ),
          1,
        );
      });

      test('revealing twice is invalidPollTransition', () async {
        await reveal();
        await expectLater(
          reveal(),
          throwsCp(CampusPulseErrorCode.invalidPollTransition),
        );
      });

      test('a draft poll cannot be revealed', () async {
        final draft = await poll.createPoll(
          sessionBuilder,
          code,
          hostToken,
          'Later?',
          ['Yes', 'No'],
        );
        await expectLater(
          reveal(pollId: draft.pollId),
          throwsCp(CampusPulseErrorCode.invalidPollTransition),
        );
      });

      test(
        'a participant token is forbidden; a bad token unauthorized',
        () async {
          await expectLater(
            reveal(token: ada.participantToken),
            throwsCp(CampusPulseErrorCode.forbidden),
          );
          await expectLater(
            reveal(token: 'x' * 43),
            throwsCp(CampusPulseErrorCode.unauthorized),
          );
          final row = await Poll.db.findById(
            sessionBuilder.build(),
            active.pollId,
          );
          expect(row!.status, PollStatus.active);
        },
      );

      test(
        'cross-room: host of room B cannot reveal a poll of room A',
        () async {
          final other = await room.createRoom(sessionBuilder, 'Other');
          // Room A's code with room B's host token.
          await expectLater(
            reveal(token: other.hostToken),
            throwsCp(CampusPulseErrorCode.unauthorized),
          );
          // Room B's code and token with room A's poll id.
          await expectLater(
            poll.revealResults(
              sessionBuilder,
              other.state.room.roomCode,
              other.hostToken,
              active.pollId,
            ),
            throwsCp(CampusPulseErrorCode.pollNotFound),
          );
        },
      );

      test('a new poll can be started after reveal', () async {
        await reveal();
        final next = await poll.createPoll(
          sessionBuilder,
          code,
          hostToken,
          'Next?',
          ['A', 'B'],
        );
        final started = await poll.startPoll(
          sessionBuilder,
          code,
          hostToken,
          next.pollId,
        );
        expect(started.status, PollStatus.active);
      });
    });

    group('result visibility in getRoomState', () {
      test(
        'before reveal: host sees live counts, participants only the total',
        () async {
          await vote(ada, 1);
          await vote(bob, 1);

          final host = await room.getRoomState(sessionBuilder, code, hostToken);
          expect(host.currentPollTotalVotes, 2);
          expect(
            [for (final o in host.currentPollResults!.options) o.votes],
            [
              0,
              2,
              0,
            ],
          );

          final part = await room.getRoomState(
            sessionBuilder,
            code,
            cy.participantToken,
          );
          expect(part.currentPollTotalVotes, 2);
          expect(part.currentPollResults, isNull);
        },
      );

      test('after reveal: everyone sees the same final results', () async {
        await vote(ada, 0);
        final revealed = await reveal();

        for (final token in [
          hostToken,
          ada.participantToken,
          cy.participantToken,
        ]) {
          final s = await room.getRoomState(sessionBuilder, code, token);
          expect(s.currentPoll!.status, PollStatus.revealed);
          expect(s.currentPollResults!.toJson(), revealed.toJson());
        }
      });

      test(
        'a participant who voted sees their own choice, not others',
        () async {
          await vote(ada, 2);
          final s = await room.getRoomState(
            sessionBuilder,
            code,
            ada.participantToken,
          );
          expect(s.viewerVoteOptionId, active.options[2].optionId);
          final other = await room.getRoomState(
            sessionBuilder,
            code,
            bob.participantToken,
          );
          expect(other.viewerVoteOptionId, isNull);
        },
      );
    });

    group('endRoom', () {
      test('ends the room and auto-reveals the active poll', () async {
        await vote(ada, 0);
        final state = await room.endRoom(sessionBuilder, code, hostToken);

        expect(state.room.status, RoomStatus.ended);
        expect(state.room.endedAt, isNotNull);
        expect(state.currentPoll!.status, PollStatus.revealed);
        expect(state.currentPollResults!.totalVotes, 1);

        // Participants can read the final results.
        final part = await room.getRoomState(
          sessionBuilder,
          code,
          bob.participantToken,
        );
        expect(part.currentPollResults!.totalVotes, 1);
      });

      test('after end: no join, poll, start, vote or reveal', () async {
        final draft = await poll.createPoll(
          sessionBuilder,
          code,
          hostToken,
          'Unused',
          ['A', 'B'],
        );
        await room.endRoom(sessionBuilder, code, hostToken);

        await expectLater(
          room.joinRoom(sessionBuilder, code, 'Late'),
          throwsCp(CampusPulseErrorCode.roomEnded),
        );
        await expectLater(
          poll.createPoll(sessionBuilder, code, hostToken, 'Q', ['A', 'B']),
          throwsCp(CampusPulseErrorCode.roomEnded),
        );
        await expectLater(
          poll.startPoll(sessionBuilder, code, hostToken, draft.pollId),
          throwsCp(CampusPulseErrorCode.roomEnded),
        );
        await expectLater(
          vote(bob, 1),
          throwsCp(CampusPulseErrorCode.roomEnded),
        );
        await expectLater(reveal(), throwsCp(CampusPulseErrorCode.roomEnded));
      });

      test('ending twice is harmless and keeps the first end time', () async {
        final first = await room.endRoom(sessionBuilder, code, hostToken);
        final second = await room.endRoom(sessionBuilder, code, hostToken);
        expect(second.room.status, RoomStatus.ended);
        expect(second.room.endedAt, first.room.endedAt);
      });

      test('participant token is forbidden; room stays open', () async {
        await expectLater(
          room.endRoom(sessionBuilder, code, ada.participantToken),
          throwsCp(CampusPulseErrorCode.forbidden),
        );
        final row = await Room.db.findFirstRow(
          sessionBuilder.build(),
          where: (t) => t.roomCode.equals(code),
        );
        expect(row!.status, RoomStatus.live);
      });
    });
  });

  // Real concurrency: no shared rollback transaction, so each request runs
  // in its own database transaction exactly as in production.
  withServerpod(
    'reveal racing with votes',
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
        'the revealed total equals the votes finally saved (10 rounds)',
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
            final draft = await endpoints.poll.createPoll(
              sessionBuilder,
              code,
              created.hostToken,
              'Race?',
              ['A', 'B'],
            );
            final p = await endpoints.poll.startPoll(
              sessionBuilder,
              code,
              created.hostToken,
              draft.pollId,
            );

            var accepted = 0;
            var rejected = 0;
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
                        CampusPulseErrorCode.pollNotActive,
                      );
                      rejected++;
                      return 0;
                    }),
            ];
            final revealFuture = endpoints.poll.revealResults(
              sessionBuilder,
              code,
              created.hostToken,
              p.pollId,
            );
            await Future.wait(votes);
            final results = await revealFuture;

            final saved = await Vote.db.count(
              sessionBuilder.build(),
              where: (t) => t.pollId.equals(p.pollId),
            );
            expect(accepted + rejected, voters.length);
            expect(saved, accepted, reason: 'round $round');
            expect(results.totalVotes, saved, reason: 'round $round');
          }
        },
      );
    },
  );
}
