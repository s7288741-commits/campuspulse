import 'package:campuspulse_server/src/common/tokens.dart';
import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Poll endpoint', (sessionBuilder, endpoints) {
    final room = endpoints.room;
    final poll = endpoints.poll;

    late String code;
    late String hostToken;
    late int roomId;
    late String adaToken;

    setUp(() async {
      final created = await room.createRoom(sessionBuilder, 'Poll room');
      code = created.state.room.roomCode;
      hostToken = created.hostToken;
      roomId = created.state.room.roomId;
      adaToken = (await room.joinRoom(
        sessionBuilder,
        code,
        'Ada',
      )).participantToken;
    });

    Future<PollInfo> draft([String q = 'Best language?']) => poll.createPoll(
      sessionBuilder,
      code,
      hostToken,
      q,
      ['Dart', 'Go', 'Rust'],
    );

    group('createPoll', () {
      test(
        'creates a draft poll with trimmed options in the given order',
        () async {
          final created = await poll.createPoll(
            sessionBuilder,
            code,
            hostToken,
            '  Which   talk next? ',
            [' Flutter ', 'Serverpod', 'Postgres'],
          );
          expect(created.status, PollStatus.draft);
          expect(created.question, 'Which talk next?');
          expect(created.options.map((o) => o.optionText), [
            'Flutter',
            'Serverpod',
            'Postgres',
          ]);
          expect(created.options.map((o) => o.displayOrder), [0, 1, 2]);
          expect(created.startedAt, isNull);
        },
      );

      test('persists the poll and all options linked to it', () async {
        final created = await draft();
        final session = sessionBuilder.build();
        final row = await Poll.db.findById(session, created.pollId);
        expect(row!.roomId, roomId);
        final options = await PollOption.db.find(
          session,
          where: (t) => t.pollId.equals(created.pollId),
        );
        expect(options.length, 3);
      });

      test(
        'participant token is forbidden; forged token is unauthorized',
        () async {
          await expectLater(
            poll.createPoll(sessionBuilder, code, adaToken, 'Q?', ['A', 'B']),
            throwsCp(CampusPulseErrorCode.forbidden),
          );
          await expectLater(
            poll.createPoll(sessionBuilder, code, Tokens.generate(), 'Q?', [
              'A',
              'B',
            ]),
            throwsCp(CampusPulseErrorCode.unauthorized),
          );
          expect(await Poll.db.count(sessionBuilder.build()), 0);
        },
      );

      test("host of another room cannot create a poll in this room", () async {
        final other = await room.createRoom(sessionBuilder, 'Other');
        await expectLater(
          poll.createPoll(sessionBuilder, code, other.hostToken, 'Q?', [
            'A',
            'B',
          ]),
          throwsCp(CampusPulseErrorCode.unauthorized),
        );
      });

      test(
        'invalid question or options are invalidInput and nothing is saved',
        () async {
          final bad = <(String, List<String>)>[
            ('   ', ['A', 'B']),
            ('x' * 201, ['A', 'B']),
            ('Q?', ['Only one']),
            ('Q?', ['1', '2', '3', '4', '5', '6', '7']),
            ('Q?', ['A', '  ']),
            ('Q?', ['A', 'x' * 81]),
            ('Q?', ['Yes', ' yes ']),
          ];
          for (final (q, opts) in bad) {
            await expectLater(
              poll.createPoll(sessionBuilder, code, hostToken, q, opts),
              throwsCp(CampusPulseErrorCode.invalidInput),
              reason: '$q / $opts',
            );
          }
          final session = sessionBuilder.build();
          expect(await Poll.db.count(session), 0);
          expect(await PollOption.db.count(session), 0);
        },
      );

      test('cannot create a poll in an ended room', () async {
        await setRoomStatus(sessionBuilder.build(), roomId, RoomStatus.ended);
        await expectLater(draft(), throwsCp(CampusPulseErrorCode.roomEnded));
      });
    });

    group('startPoll', () {
      test('activates the poll and makes the room live', () async {
        final p = await draft();
        final started = await poll.startPoll(
          sessionBuilder,
          code,
          hostToken,
          p.pollId,
        );
        expect(started.status, PollStatus.active);
        expect(started.startedAt, isNotNull);
        expect(started.options.length, 3);

        final state = await room.getRoomState(sessionBuilder, code, hostToken);
        expect(state.room.status, RoomStatus.live);
        expect(state.currentPoll!.pollId, p.pollId);
      });

      test('cannot start the same poll twice', () async {
        final p = await draft();
        await poll.startPoll(sessionBuilder, code, hostToken, p.pollId);
        await expectLater(
          poll.startPoll(sessionBuilder, code, hostToken, p.pollId),
          throwsCp(CampusPulseErrorCode.invalidPollTransition),
        );
      });

      test('starting a second poll closes the running one', () async {
        final first = await draft('First?');
        final second = await draft('Second?');
        await poll.startPoll(sessionBuilder, code, hostToken, first.pollId);
        final started = await poll.startPoll(
          sessionBuilder,
          code,
          hostToken,
          second.pollId,
        );
        expect(started.status, PollStatus.active);

        final s = sessionBuilder.build();
        final firstRow = await Poll.db.findById(s, first.pollId);
        expect(firstRow!.status, PollStatus.closed);
        expect(firstRow.closedAt, isNotNull);
        expect(firstRow.revealedAt, isNull, reason: 'closed, not revealed');
        final active = await Poll.db.count(
          s,
          where: (t) =>
              t.roomId.equals(roomId) & t.status.equals(PollStatus.active),
        );
        expect(active, 1);
      });

      test('a revealed poll cannot be started again', () async {
        final p = await draft();
        await setPollStatus(
          sessionBuilder.build(),
          p.pollId,
          PollStatus.revealed,
          revealedAt: DateTime.now().toUtc(),
        );
        await expectLater(
          poll.startPoll(sessionBuilder, code, hostToken, p.pollId),
          throwsCp(CampusPulseErrorCode.invalidPollTransition),
        );
      });

      test(
        "cross-room: another room's poll id is pollNotFound and stays draft",
        () async {
          final other = await room.createRoom(sessionBuilder, 'Other');
          final foreign = await poll.createPoll(
            sessionBuilder,
            other.state.room.roomCode,
            other.hostToken,
            'Theirs?',
            ['A', 'B'],
          );

          await expectLater(
            poll.startPoll(sessionBuilder, code, hostToken, foreign.pollId),
            throwsCp(CampusPulseErrorCode.pollNotFound),
          );
          await expectLater(
            poll.startPoll(sessionBuilder, code, hostToken, 999999),
            throwsCp(CampusPulseErrorCode.pollNotFound),
          );
          final row = await Poll.db.findById(
            sessionBuilder.build(),
            foreign.pollId,
          );
          expect(row!.status, PollStatus.draft);
        },
      );

      test('participant cannot start a poll', () async {
        final p = await draft();
        await expectLater(
          poll.startPoll(sessionBuilder, code, adaToken, p.pollId),
          throwsCp(CampusPulseErrorCode.forbidden),
        );
      });

      test('cannot start a poll in an ended room', () async {
        final p = await draft();
        await setRoomStatus(sessionBuilder.build(), roomId, RoomStatus.ended);
        await expectLater(
          poll.startPoll(sessionBuilder, code, hostToken, p.pollId),
          throwsCp(CampusPulseErrorCode.roomEnded),
        );
      });
    });

    group('room state visibility', () {
      test('participants never see drafts; the host sees every poll', () async {
        await draft('Secret upcoming question?');

        final adaView = await room.getRoomState(sessionBuilder, code, adaToken);
        expect(adaView.currentPoll, isNull);
        expect(adaView.polls, isNull);

        final hostView = await room.getRoomState(
          sessionBuilder,
          code,
          hostToken,
        );
        expect(hostView.polls!.single.question, 'Secret upcoming question?');
        expect(hostView.currentPoll, isNull);
      });

      test('late joiner sees the active poll with its options', () async {
        final p = await draft();
        await poll.startPoll(sessionBuilder, code, hostToken, p.pollId);

        final late = await room.joinRoom(sessionBuilder, code, 'Latecomer');
        expect(late.state.currentPoll!.pollId, p.pollId);
        expect(late.state.currentPoll!.status, PollStatus.active);
        expect(late.state.currentPoll!.options.map((o) => o.optionText), [
          'Dart',
          'Go',
          'Rust',
        ]);
      });

      test(
        'with nothing running, current poll is the most recently started one',
        () async {
          final a = await draft('A?');
          final b = await draft('B?');
          await poll.startPoll(sessionBuilder, code, hostToken, a.pollId);
          await poll.revealResults(sessionBuilder, code, hostToken, a.pollId);
          await poll.startPoll(sessionBuilder, code, hostToken, b.pollId);
          await poll.endPoll(sessionBuilder, code, hostToken, b.pollId);

          final view = await room.getRoomState(sessionBuilder, code, adaToken);
          expect(view.currentPoll!.pollId, b.pollId);
          expect(view.currentPoll!.status, PollStatus.closed);
          expect(
            view.currentPollResults,
            isNull,
            reason: 'closed is not revealed: participants see no counts',
          );
        },
      );
    });
  });

  // Real concurrency: no wrapping test transaction, so each call uses its own
  // database connection, like two phones. Data is deleted after each test.
  withServerpod(
    'Poll endpoint concurrency',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      final createdRoomIds = <int>[];
      tearDown(() async {
        final session = sessionBuilder.build();
        await Room.db.deleteWhere(
          session,
          where: (t) => t.id.inSet(createdRoomIds.toSet()),
        );
        createdRoomIds.clear();
      });

      test(
        'two simultaneous startPoll calls never leave two active polls (10 rounds)',
        () async {
          for (var round = 0; round < 10; round++) {
            final created = await endpoints.room.createRoom(
              sessionBuilder,
              'Race $round',
            );
            createdRoomIds.add(created.state.room.roomId);
            final code = created.state.room.roomCode;
            final p1 = await endpoints.poll.createPoll(
              sessionBuilder,
              code,
              created.hostToken,
              'One?',
              ['A', 'B'],
            );
            final p2 = await endpoints.poll.createPoll(
              sessionBuilder,
              code,
              created.hostToken,
              'Two?',
              ['A', 'B'],
            );

            Future<Object> attempt(int pollId) => endpoints.poll
                .startPoll(sessionBuilder, code, created.hostToken, pollId)
                .then<Object>((v) => v, onError: (Object e) => e);
            final outcomes = await Future.wait([
              attempt(p1.pollId),
              attempt(p2.pollId),
            ]);

            // Both succeed, one after the other: the second closes the first.
            expect(
              outcomes.whereType<PollInfo>().length,
              2,
              reason: 'round $round: $outcomes',
            );
            final closed = await Poll.db.count(
              sessionBuilder.build(),
              where: (t) =>
                  t.roomId.equals(created.state.room.roomId) &
                  t.status.equals(PollStatus.closed),
            );
            expect(closed, 1, reason: 'round $round');

            final active = await Poll.db.count(
              sessionBuilder.build(),
              where: (t) =>
                  t.roomId.equals(created.state.room.roomId) &
                  t.status.equals(PollStatus.active),
            );
            expect(active, 1, reason: 'round $round');
          }
        },
      );
    },
  );
}
