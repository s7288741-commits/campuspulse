import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('saved polls', (sessionBuilder, endpoints) {
    final room = endpoints.room;
    final poll = endpoints.poll;

    late String code;
    late String host;
    late JoinResult ada;

    setUp(() async {
      final created = await room.createRoom(sessionBuilder, 'Draft room');
      code = created.state.room.roomCode;
      host = created.hostToken;
      ada = await room.joinRoom(sessionBuilder, code, 'Ada');
    });

    Future<PollInfo> draft(String q, {int? seconds}) => poll.createPoll(
      sessionBuilder,
      code,
      host,
      q,
      ['Yes', 'No'],
      durationSeconds: seconds,
    );

    Future<PollInfo> launch(String q) =>
        poll.launchPoll(sessionBuilder, code, host, q, ['A', 'B']);

    Future<List<PollInfo>> drafts() async {
      final state = await room.getRoomState(sessionBuilder, code, host);
      return [
        for (final p in state.polls!)
          if (p.status == PollStatus.draft) p,
      ]..sort((a, b) => a.queuePosition.compareTo(b.queuePosition));
    }

    test(
      'a timer saved with a draft runs when "Next poll" starts it',
      () async {
        final first = await launch('First?');
        final saved = await draft('Timed?', seconds: 60);
        expect(saved.timer?.durationMs, 60000);
        expect(saved.timer?.endsAt, isNull, reason: 'not running yet');

        final started = await poll.startNextPoll(
          sessionBuilder,
          code,
          host,
          first.pollId,
        );
        expect(started.pollId, saved.pollId);
        expect(started.timer?.durationMs, 60000);
        final left = started.timer!.endsAt!.difference(
          started.timer!.serverNow,
        );
        expect(left.inSeconds, inInclusiveRange(58, 60));
      },
    );

    test(
      'a timer given at the start wins; an untimed draft stays untimed',
      () async {
        final timed = await draft('Timed?', seconds: 60);
        final started = await poll.startPoll(
          sessionBuilder,
          code,
          host,
          timed.pollId,
          durationSeconds: 120,
        );
        expect(started.timer?.durationMs, 120000);
        final plain = await draft('Plain?');
        final running = await poll.startPoll(
          sessionBuilder,
          code,
          host,
          plain.pollId,
        );
        expect(running.timer, isNull);
      },
    );

    test('a bad timer is refused and nothing is saved', () async {
      await expectLater(
        draft('Too short?', seconds: 5),
        throwsCp(CampusPulseErrorCode.invalidInput),
      );
      expect(await drafts(), isEmpty);
    });

    test('editing replaces question, kind, options and timer', () async {
      final saved = await draft('Old?', seconds: 60);
      final edited = await poll.updateDraftPoll(
        sessionBuilder,
        code,
        host,
        saved.pollId,
        'Capital of India?',
        ['Mumbai', 'New Delhi', 'Pune'],
        kind: PollKind.quiz,
        correctOption: 1,
      );
      expect(edited.pollId, saved.pollId);
      expect(edited.queuePosition, saved.queuePosition);
      expect(edited.kind, PollKind.quiz);
      expect(edited.timer, isNull, reason: 'the timer was left out');
      expect(edited.options.every((o) => o.isCorrect == null), isTrue);

      final list = await drafts();
      expect(list.single.question, 'Capital of India?');
      expect(
        [for (final o in list.single.options) o.optionText],
        ['Mumbai', 'New Delhi', 'Pune'],
      );
      // The new right answer is the one that scores.
      await poll.startPoll(sessionBuilder, code, host, saved.pollId);
      final results = await poll.revealResults(
        sessionBuilder,
        code,
        host,
        saved.pollId,
      );
      expect(results.pollId, saved.pollId);
      final after = await room.getRoomState(sessionBuilder, code, host);
      expect(
        [for (final o in after.currentPoll!.options) o.isCorrect],
        [false, true, false],
      );
    });

    test(
      'drafts start in the order the host chose; new ones go last',
      () async {
        final running = await launch('Running?');
        final a = await draft('A?');
        final b = await draft('B?');
        final c = await draft('C?');
        final moved = await poll.reorderDraftPolls(sessionBuilder, code, host, [
          c.pollId,
          a.pollId,
          b.pollId,
        ]);
        expect(
          [for (final p in moved) p.pollId],
          [c.pollId, a.pollId, b.pollId],
        );
        final d = await draft('D?');
        expect(
          [for (final p in await drafts()) p.pollId],
          [c.pollId, a.pollId, b.pollId, d.pollId],
        );
        final next = await poll.startNextPoll(
          sessionBuilder,
          code,
          host,
          running.pollId,
        );
        expect(next.pollId, c.pollId);
      },
    );

    test('reordering must name every draft exactly once', () async {
      final a = await draft('A?');
      final b = await draft('B?');
      final other = await room.createRoom(sessionBuilder, 'Other');
      final foreign = await poll.createPoll(
        sessionBuilder,
        other.state.room.roomCode,
        other.hostToken,
        'Foreign?',
        ['Yes', 'No'],
      );
      for (final ids in [
        [a.pollId],
        [a.pollId, a.pollId],
        [a.pollId, foreign.pollId],
        [a.pollId, b.pollId, foreign.pollId],
      ]) {
        await expectLater(
          poll.reorderDraftPolls(sessionBuilder, code, host, ids),
          throwsCp(CampusPulseErrorCode.invalidInput),
        );
      }
      expect(
        [for (final p in await drafts()) p.pollId],
        [a.pollId, b.pollId],
      );
    });

    test('a deleted draft is gone and never starts', () async {
      final running = await launch('Running?');
      final a = await draft('A?');
      final b = await draft('B?');
      await poll.deleteDraftPoll(sessionBuilder, code, host, a.pollId);
      expect((await drafts()).single.pollId, b.pollId);
      final next = await poll.startNextPoll(
        sessionBuilder,
        code,
        host,
        running.pollId,
      );
      expect(next.pollId, b.pollId);
    });

    test('a started poll can be neither edited nor deleted', () async {
      final live = await launch('Live?');
      await expectLater(
        poll.deleteDraftPoll(sessionBuilder, code, host, live.pollId),
        throwsCp(CampusPulseErrorCode.invalidPollTransition),
      );
      await expectLater(
        poll.updateDraftPoll(
          sessionBuilder,
          code,
          host,
          live.pollId,
          'Changed?',
          ['X', 'Y'],
        ),
        throwsCp(CampusPulseErrorCode.invalidPollTransition),
      );
      final state = await room.getRoomState(sessionBuilder, code, host);
      expect(state.currentPoll!.question, 'Live?');
    });

    test('only this room\'s host may edit, delete or reorder', () async {
      final a = await draft('A?');
      final other = await room.createRoom(sessionBuilder, 'Other');
      Future<void> refused(
        String c,
        String token,
        CampusPulseErrorCode why,
      ) async {
        await expectLater(
          poll.deleteDraftPoll(sessionBuilder, c, token, a.pollId),
          throwsCp(why),
        );
        await expectLater(
          poll.updateDraftPoll(
            sessionBuilder,
            c,
            token,
            a.pollId,
            'Hacked?',
            ['X', 'Y'],
          ),
          throwsCp(why),
        );
      }

      await refused(code, ada.participantToken, CampusPulseErrorCode.forbidden);
      await refused(code, 'nonsense', CampusPulseErrorCode.unauthorized);
      await refused(
        other.state.room.roomCode,
        other.hostToken,
        CampusPulseErrorCode.pollNotFound,
      );
      await expectLater(
        poll.reorderDraftPolls(
          sessionBuilder,
          code,
          ada.participantToken,
          [a.pollId],
        ),
        throwsCp(CampusPulseErrorCode.forbidden),
      );
      expect((await drafts()).single.question, 'A?');
    });
  });
}
