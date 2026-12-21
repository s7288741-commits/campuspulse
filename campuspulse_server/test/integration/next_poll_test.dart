import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('next poll', (sessionBuilder, endpoints) {
    final room = endpoints.room;
    final poll = endpoints.poll;

    late String code;
    late String hostToken;
    late JoinResult ada;

    setUp(() async {
      final created = await room.createRoom(sessionBuilder, 'Next room');
      code = created.state.room.roomCode;
      hostToken = created.hostToken;
      ada = await room.joinRoom(sessionBuilder, code, 'Ada');
    });

    Future<PollInfo> draft(String q) =>
        poll.createPoll(sessionBuilder, code, hostToken, q, ['Yes', 'No']);

    Future<List<PollInfo>> hostPolls() async =>
        (await room.getRoomState(sessionBuilder, code, hostToken)).polls!;

    test('starts the oldest draft and keeps earlier results', () async {
      final first = await poll.launchPoll(
        sessionBuilder,
        code,
        hostToken,
        'First?',
        ['A', 'B'],
      );
      final second = await draft('Second?');
      final third = await draft('Third?');
      await poll.submitVote(
        sessionBuilder,
        code,
        ada.participantToken,
        first.pollId,
        first.options.first.optionId,
      );
      final revealed = await poll.revealResults(
        sessionBuilder,
        code,
        hostToken,
        first.pollId,
      );

      final next = await poll.startNextPoll(
        sessionBuilder,
        code,
        hostToken,
        first.pollId,
      );
      expect(next.pollId, second.pollId, reason: 'oldest draft first');
      expect(next.status, PollStatus.active);
      expect(next.timer, isNull, reason: 'untimed unless asked');

      final polls = {for (final p in await hostPolls()) p.pollId: p};
      expect(polls[first.pollId]!.status, PollStatus.revealed);
      expect(polls[third.pollId]!.status, PollStatus.draft);
      final again = await poll.getPollResults(
        sessionBuilder,
        code,
        ada.participantToken,
        first.pollId,
      );
      expect(again.totalVotes, 1);
      expect(again.toJson(), revealed.toJson(), reason: 'results unchanged');

      final last = await poll.startNextPoll(
        sessionBuilder,
        code,
        hostToken,
        second.pollId,
        durationSeconds: 30,
      );
      expect(last.pollId, third.pollId);
      expect(last.timer!.durationMs, 30000);
      expect(
        {for (final p in await hostPolls()) p.pollId: p.status}[second.pollId],
        PollStatus.closed,
        reason: 'the poll still running is closed first, not revealed',
      );
    });

    test('repeating the same request changes nothing', () async {
      final first = await poll.launchPoll(
        sessionBuilder,
        code,
        hostToken,
        'First?',
        ['A', 'B'],
      );
      final second = await draft('Second?');
      final third = await draft('Third?');

      final a = await poll.startNextPoll(
        sessionBuilder,
        code,
        hostToken,
        first.pollId,
      );
      final b = await poll.startNextPoll(
        sessionBuilder,
        code,
        hostToken,
        first.pollId,
      );
      expect(a.pollId, second.pollId);
      expect(b.pollId, second.pollId, reason: 'no draft is skipped');
      final statuses = {
        for (final p in await hostPolls()) p.pollId: p.status,
      };
      expect(statuses[second.pollId], PollStatus.active);
      expect(statuses[third.pollId], PollStatus.draft);
    });

    test('no draft left: noNextPoll, and nothing changes', () async {
      final only = await poll.launchPoll(
        sessionBuilder,
        code,
        hostToken,
        'Only?',
        ['A', 'B'],
      );
      await expectLater(
        poll.startNextPoll(sessionBuilder, code, hostToken, only.pollId),
        throwsCp(CampusPulseErrorCode.noNextPoll),
      );
      final polls = await hostPolls();
      expect(polls.single.status, PollStatus.active);
    });

    test(
      'refuses a draft, other rooms, participants and ended rooms',
      () async {
        final d = await draft('Not started?');
        await expectLater(
          poll.startNextPoll(sessionBuilder, code, hostToken, d.pollId),
          throwsCp(CampusPulseErrorCode.invalidPollTransition),
        );

        final first = await poll.startPoll(
          sessionBuilder,
          code,
          hostToken,
          d.pollId,
        );
        await draft('Queued?');
        await expectLater(
          poll.startNextPoll(
            sessionBuilder,
            code,
            ada.participantToken,
            first.pollId,
          ),
          throwsCp(CampusPulseErrorCode.forbidden),
        );

        final other = await room.createRoom(sessionBuilder, 'Other');
        final otherPoll = await poll.launchPoll(
          sessionBuilder,
          other.state.room.roomCode,
          other.hostToken,
          'Other?',
          ['A', 'B'],
        );
        await expectLater(
          poll.startNextPoll(sessionBuilder, code, hostToken, otherPoll.pollId),
          throwsCp(CampusPulseErrorCode.pollNotFound),
        );
        await expectLater(
          poll.startNextPoll(
            sessionBuilder,
            other.state.room.roomCode,
            hostToken,
            first.pollId,
          ),
          throwsCp(CampusPulseErrorCode.unauthorized),
        );

        await room.endRoom(sessionBuilder, code, hostToken);
        await expectLater(
          poll.startNextPoll(sessionBuilder, code, hostToken, first.pollId),
          throwsCp(CampusPulseErrorCode.roomEnded),
        );
      },
    );
  });

  withServerpod(
    'next poll under concurrent clicks',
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

      test('ten clicks at once start exactly one poll', () async {
        final room = endpoints.room;
        final poll = endpoints.poll;
        final created = await room.createRoom(sessionBuilder, 'Clicks');
        roomIds.add(created.state.room.roomId);
        final code = created.state.room.roomCode;
        final host = created.hostToken;
        final first = await poll.launchPoll(
          sessionBuilder,
          code,
          host,
          'First?',
          ['A', 'B'],
        );
        final second = await poll.createPoll(
          sessionBuilder,
          code,
          host,
          'Second?',
          ['A', 'B'],
        );
        final third = await poll.createPoll(
          sessionBuilder,
          code,
          host,
          'Third?',
          ['A', 'B'],
        );

        final results = await Future.wait([
          for (var i = 0; i < 10; i++)
            poll.startNextPoll(sessionBuilder, code, host, first.pollId),
        ]);
        expect(results.map((p) => p.pollId).toSet(), {second.pollId});
        final state = await room.getRoomState(sessionBuilder, code, host);
        final statuses = {for (final p in state.polls!) p.pollId: p.status};
        expect(statuses, {
          first.pollId: PollStatus.closed,
          second.pollId: PollStatus.active,
          third.pollId: PollStatus.draft,
        });
      });
    },
  );
}
