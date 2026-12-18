import 'package:campuspulse_server/src/common/tokens.dart';
import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart' show DatabaseUniqueViolationException;
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('poll.submitVote', (sessionBuilder, endpoints) {
    final room = endpoints.room;
    final poll = endpoints.poll;

    late String code;
    late String hostToken;
    late int roomId;
    late JoinResult ada;
    late JoinResult bob;
    late PollInfo active;

    setUp(() async {
      final created = await room.createRoom(sessionBuilder, 'Vote room');
      code = created.state.room.roomCode;
      hostToken = created.hostToken;
      roomId = created.state.room.roomId;
      ada = await room.joinRoom(sessionBuilder, code, 'Ada');
      bob = await room.joinRoom(sessionBuilder, code, 'Bob');
      final p = await poll.createPoll(
        sessionBuilder,
        code,
        hostToken,
        'Tabs or spaces?',
        ['Tabs', 'Spaces'],
      );
      active = await poll.startPoll(sessionBuilder, code, hostToken, p.pollId);
    });

    int optionId(PollInfo p, int i) => p.options[i].optionId;
    Future<VoteReceipt> vote(
      JoinResult who,
      PollInfo p,
      int i, {
      String? roomCode,
    }) => poll.submitVote(
      sessionBuilder,
      roomCode ?? code,
      who.participantToken,
      p.pollId,
      optionId(p, i),
    );

    test('saves the vote and returns only the total count', () async {
      final receipt = await vote(ada, active, 1);
      expect(receipt.pollId, active.pollId);
      expect(receipt.optionId, optionId(active, 1));
      expect(receipt.totalVotes, 1);

      final rows = await Vote.db.find(sessionBuilder.build());
      expect(rows.single.participantId, ada.participantId);
      expect(rows.single.optionId, optionId(active, 1));
    });

    test('total grows with each participant', () async {
      await vote(ada, active, 0);
      final second = await vote(bob, active, 1);
      expect(second.totalVotes, 2);
    });

    test(
      'a second vote by the same participant is alreadyVoted, first vote kept',
      () async {
        await vote(ada, active, 0);
        await expectLater(
          vote(ada, active, 1),
          throwsCp(CampusPulseErrorCode.alreadyVoted),
        );
        final rows = await Vote.db.find(sessionBuilder.build());
        expect(rows.single.optionId, optionId(active, 0));
      },
    );

    test('reconnecting participant sees their vote and the total', () async {
      await vote(ada, active, 1);
      final adaView = await room.getRoomState(
        sessionBuilder,
        code,
        ada.participantToken,
      );
      expect(adaView.viewerVoteOptionId, optionId(active, 1));
      expect(adaView.currentPollTotalVotes, 1);

      final bobView = await room.getRoomState(
        sessionBuilder,
        code,
        bob.participantToken,
      );
      expect(bobView.viewerVoteOptionId, isNull);
      expect(bobView.currentPollTotalVotes, 1);

      final hostView = await room.getRoomState(sessionBuilder, code, hostToken);
      expect(hostView.viewerVoteOptionId, isNull);
      expect(hostView.currentPollTotalVotes, 1);
    });

    test('voting in a draft poll is pollNotActive', () async {
      final draft = await poll.createPoll(
        sessionBuilder,
        code,
        hostToken,
        'Later?',
        ['A', 'B'],
      );
      await expectLater(
        vote(ada, draft, 0),
        throwsCp(CampusPulseErrorCode.pollNotActive),
      );
    });

    test('voting in a revealed poll is pollNotActive', () async {
      await setPollStatus(
        sessionBuilder.build(),
        active.pollId,
        PollStatus.revealed,
        revealedAt: DateTime.now().toUtc(),
      );
      await expectLater(
        vote(ada, active, 0),
        throwsCp(CampusPulseErrorCode.pollNotActive),
      );
      expect(await Vote.db.count(sessionBuilder.build()), 0);
    });

    test('voting in an ended room is roomEnded', () async {
      await setRoomStatus(sessionBuilder.build(), roomId, RoomStatus.ended);
      await expectLater(
        vote(ada, active, 0),
        throwsCp(CampusPulseErrorCode.roomEnded),
      );
    });

    test("an option of another poll is invalidOption", () async {
      final other = await poll.createPoll(
        sessionBuilder,
        code,
        hostToken,
        'Other?',
        ['X', 'Y'],
      );
      await expectLater(
        poll.submitVote(
          sessionBuilder,
          code,
          ada.participantToken,
          active.pollId,
          other.options[0].optionId,
        ),
        throwsCp(CampusPulseErrorCode.invalidOption),
      );
      await expectLater(
        poll.submitVote(
          sessionBuilder,
          code,
          ada.participantToken,
          active.pollId,
          999999,
        ),
        throwsCp(CampusPulseErrorCode.invalidOption),
      );
      expect(await Vote.db.count(sessionBuilder.build()), 0);
    });

    test('unknown poll id is pollNotFound', () async {
      await expectLater(
        poll.submitVote(
          sessionBuilder,
          code,
          ada.participantToken,
          999999,
          optionId(active, 0),
        ),
        throwsCp(CampusPulseErrorCode.pollNotFound),
      );
    });

    group('cross-room and identity attacks', () {
      late CreateRoomFixture other;

      setUp(() async {
        final created = await room.createRoom(sessionBuilder, 'Other room');
        final otherCode = created.state.room.roomCode;
        final eve = await room.joinRoom(sessionBuilder, otherCode, 'Eve');
        final p = await poll.createPoll(
          sessionBuilder,
          otherCode,
          created.hostToken,
          'Theirs?',
          ['A', 'B'],
        );
        final started = await poll.startPoll(
          sessionBuilder,
          otherCode,
          created.hostToken,
          p.pollId,
        );
        other = CreateRoomFixture(otherCode, eve, started);
      });

      test(
        "participant cannot vote in another room's poll via their own room code",
        () async {
          await expectLater(
            poll.submitVote(
              sessionBuilder,
              code,
              ada.participantToken,
              other.poll.pollId,
              other.poll.options[0].optionId,
            ),
            throwsCp(CampusPulseErrorCode.pollNotFound),
          );
        },
      );

      test(
        "participant's token is rejected with another room's code",
        () async {
          await expectLater(
            vote(ada, other.poll, 0, roomCode: other.code),
            throwsCp(CampusPulseErrorCode.unauthorized),
          );
          expect(await Vote.db.count(sessionBuilder.build()), 0);
        },
      );

      test('forged token is unauthorized; the host cannot vote', () async {
        await expectLater(
          poll.submitVote(
            sessionBuilder,
            code,
            Tokens.generate(),
            active.pollId,
            optionId(active, 0),
          ),
          throwsCp(CampusPulseErrorCode.unauthorized),
        );
        await expectLater(
          poll.submitVote(
            sessionBuilder,
            code,
            hostToken,
            active.pollId,
            optionId(active, 0),
          ),
          throwsCp(CampusPulseErrorCode.forbidden),
        );
        expect(await Vote.db.count(sessionBuilder.build()), 0);
      });
    });

    test(
      'PostgreSQL itself rejects a duplicate vote row (endpoint bypassed)',
      () async {
        final session = sessionBuilder.build();
        final row = Vote(
          pollId: active.pollId,
          participantId: ada.participantId,
          optionId: optionId(active, 0),
          createdAt: DateTime.now().toUtc(),
        );
        await Vote.db.insertRow(session, row);
        await expectLater(
          Vote.db.insertRow(
            session,
            row.copyWith(optionId: optionId(active, 1)),
          ),
          throwsA(
            isA<DatabaseUniqueViolationException>().having(
              (e) => e.constraintName,
              'constraintName',
              'vote_poll_participant_unique_idx',
            ),
          ),
        );
      },
    );
  });

  // Real concurrency: no wrapping test transaction; each call uses its own
  // database connection, like separate phones. Data is deleted afterwards.
  withServerpod(
    'poll.submitVote concurrency',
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

      Future<(String, String, PollInfo)> liveRoom(String name) async {
        final created = await endpoints.room.createRoom(sessionBuilder, name);
        roomIds.add(created.state.room.roomId);
        final code = created.state.room.roomCode;
        final p = await endpoints.poll.createPoll(
          sessionBuilder,
          code,
          created.hostToken,
          'Q?',
          ['A', 'B', 'C'],
        );
        final started = await endpoints.poll.startPoll(
          sessionBuilder,
          code,
          created.hostToken,
          p.pollId,
        );
        return (code, created.hostToken, started);
      }

      Future<Object> attempt(Future<VoteReceipt> f) =>
          f.then<Object>((v) => v, onError: (Object e) => e);

      test(
        'same participant double-submits at the same instant: exactly one vote (10 rounds)',
        () async {
          for (var round = 0; round < 10; round++) {
            final (code, _, p) = await liveRoom('Double $round');
            final ada = await endpoints.room.joinRoom(
              sessionBuilder,
              code,
              'Ada',
            );
            final outcomes = await Future.wait([
              attempt(
                endpoints.poll.submitVote(
                  sessionBuilder,
                  code,
                  ada.participantToken,
                  p.pollId,
                  p.options[0].optionId,
                ),
              ),
              attempt(
                endpoints.poll.submitVote(
                  sessionBuilder,
                  code,
                  ada.participantToken,
                  p.pollId,
                  p.options[1].optionId,
                ),
              ),
            ]);
            expect(
              outcomes.whereType<VoteReceipt>().length,
              1,
              reason: 'round $round: $outcomes',
            );
            expect(
              outcomes.whereType<CampusPulseException>().single.code,
              CampusPulseErrorCode.alreadyVoted,
              reason: 'round $round: $outcomes',
            );
            final saved = await Vote.db.count(
              sessionBuilder.build(),
              where: (t) => t.pollId.equals(p.pollId),
            );
            expect(saved, 1, reason: 'round $round');
          }
        },
      );

      test(
        '25 participants vote at the same instant: all 25 saved, counts consistent',
        () async {
          final (code, _, p) = await liveRoom('Crowd');
          final people = [
            for (var i = 0; i < 25; i++)
              await endpoints.room.joinRoom(sessionBuilder, code, 'P$i'),
          ];
          final receipts = await Future.wait([
            for (var i = 0; i < people.length; i++)
              endpoints.poll.submitVote(
                sessionBuilder,
                code,
                people[i].participantToken,
                p.pollId,
                p.options[i % 3].optionId,
              ),
          ]);
          expect(receipts.length, 25);
          // A receipt's total is a snapshot taken inside its own transaction:
          // votes committing at the same instant are not visible to each
          // other, so it is a lower bound, never more than the real total.
          for (final r in receipts) {
            expect(r.totalVotes, inInclusiveRange(1, 25));
          }

          // The authoritative number comes from PostgreSQL after all commits.
          final after = await endpoints.room.getRoomState(
            sessionBuilder,
            code,
            people.first.participantToken,
          );
          expect(after.currentPollTotalVotes, 25);

          final session = sessionBuilder.build();
          expect(
            await Vote.db.count(
              session,
              where: (t) => t.pollId.equals(p.pollId),
            ),
            25,
          );
          for (var i = 0; i < 3; i++) {
            final n = await Vote.db.count(
              session,
              where: (t) =>
                  t.pollId.equals(p.pollId) &
                  t.optionId.equals(p.options[i].optionId),
            );
            expect(n, [9, 8, 8][i], reason: 'option $i');
          }
        },
      );
    },
  );
}

/// Another room with a participant and an active poll, for cross-room tests.
class CreateRoomFixture {
  CreateRoomFixture(this.code, this.participant, this.poll);
  final String code;
  final JoinResult participant;
  final PollInfo poll;
}
