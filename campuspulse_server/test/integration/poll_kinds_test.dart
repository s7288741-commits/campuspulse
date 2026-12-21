import 'dart:convert';

import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('poll kinds', (sessionBuilder, endpoints) {
    final room = endpoints.room;
    final poll = endpoints.poll;
    final quiz = endpoints.quiz;

    late String code;
    late String host;
    late JoinResult ada;
    late JoinResult bob;
    late JoinResult cleo;

    setUp(() async {
      final created = await room.createRoom(sessionBuilder, 'Kinds');
      code = created.state.room.roomCode;
      host = created.hostToken;
      ada = await room.joinRoom(sessionBuilder, code, 'Ada');
      bob = await room.joinRoom(sessionBuilder, code, 'Bob');
      cleo = await room.joinRoom(sessionBuilder, code, 'Cleo');
    });

    Future<PollInfo> launch(
      PollKind kind, {
      List<String> options = const ['A', 'B', 'C'],
      int? correctOption,
      int? ratingMin,
      int? ratingMax,
    }) => poll.launchPoll(
      sessionBuilder,
      code,
      host,
      'Which?',
      options,
      kind: kind,
      correctOption: correctOption,
      ratingMin: ratingMin,
      ratingMax: ratingMax,
    );

    Future<void> vote(JoinResult who, PollInfo p, int index) => poll.submitVote(
      sessionBuilder,
      code,
      who.participantToken,
      p.pollId,
      p.options[index].optionId,
    );

    Future<PollResults> hostResults(PollInfo p) =>
        poll.getPollResults(sessionBuilder, code, host, p.pollId);

    group('input rules', () {
      test('a poll without a kind is a single choice poll', () async {
        final p = await poll.createPoll(sessionBuilder, code, host, 'Old?', [
          'A',
          'B',
        ]);
        expect(p.kind, PollKind.choice);
      });

      test('rating scales: defaults, custom, and refused ranges', () async {
        final d = await launch(PollKind.rating, options: const []);
        expect(d.options.map((o) => o.optionText), ['1', '2', '3', '4', '5']);
        final wide = await launch(
          PollKind.rating,
          options: const [],
          ratingMin: 0,
          ratingMax: 10,
        );
        expect(wide.options, hasLength(11));
        for (final (min, max) in [(5, 5), (-1, 5), (1, 11), (6, 2)]) {
          await expectLater(
            launch(
              PollKind.rating,
              options: const [],
              ratingMin: min,
              ratingMax: max,
            ),
            throwsCp(CampusPulseErrorCode.invalidInput),
            reason: '$min-$max',
          );
        }
        await expectLater(
          launch(PollKind.rating),
          throwsCp(CampusPulseErrorCode.invalidInput),
          reason: 'a rating poll takes no options',
        );
      });

      test('word cloud takes no options; quiz needs a valid answer', () async {
        await expectLater(
          launch(PollKind.wordCloud),
          throwsCp(CampusPulseErrorCode.invalidInput),
        );
        final w = await launch(PollKind.wordCloud, options: const []);
        expect(w.options, isEmpty);
        for (final bad in [null, -1, 3]) {
          await expectLater(
            launch(PollKind.quiz, correctOption: bad),
            throwsCp(CampusPulseErrorCode.invalidInput),
            reason: 'correctOption $bad',
          );
        }
        await expectLater(
          launch(PollKind.choice, correctOption: 0),
          throwsCp(CampusPulseErrorCode.invalidInput),
        );
        await expectLater(
          launch(PollKind.multiChoice, ratingMax: 5),
          throwsCp(CampusPulseErrorCode.invalidInput),
        );
      });

      test('each poll takes only its own kind of answer', () async {
        final multi = await launch(PollKind.multiChoice);
        await expectLater(
          vote(ada, multi, 0),
          throwsCp(CampusPulseErrorCode.invalidInput),
        );
        final word = await launch(PollKind.wordCloud, options: const []);
        await expectLater(
          poll.submitChoices(
            sessionBuilder,
            code,
            ada.participantToken,
            word.pollId,
            [1],
          ),
          throwsCp(CampusPulseErrorCode.invalidInput),
        );
        final single = await launch(PollKind.choice);
        await expectLater(
          poll.submitText(
            sessionBuilder,
            code,
            ada.participantToken,
            single.pollId,
            'hello',
          ),
          throwsCp(CampusPulseErrorCode.invalidInput),
        );
        await expectLater(
          poll.submitChoices(
            sessionBuilder,
            code,
            ada.participantToken,
            single.pollId,
            [single.options.first.optionId],
          ),
          throwsCp(CampusPulseErrorCode.invalidInput),
        );
      });
    });

    group('multiple choice, several answers', () {
      test('counts each pick; the total is people; one answer each', () async {
        final p = await launch(PollKind.multiChoice);
        final [a, b, c] = [for (final o in p.options) o.optionId];
        await poll.submitChoices(
          sessionBuilder,
          code,
          ada.participantToken,
          p.pollId,
          [a, c],
        );
        await poll.submitChoices(
          sessionBuilder,
          code,
          bob.participantToken,
          p.pollId,
          [a],
        );
        await expectLater(
          poll.submitChoices(
            sessionBuilder,
            code,
            ada.participantToken,
            p.pollId,
            [b],
          ),
          throwsCp(CampusPulseErrorCode.alreadyVoted),
        );
        for (final bad in [
          <int>[],
          [b, b],
        ]) {
          await expectLater(
            poll.submitChoices(
              sessionBuilder,
              code,
              cleo.participantToken,
              p.pollId,
              bad,
            ),
            throwsCp(CampusPulseErrorCode.invalidInput),
            reason: '$bad',
          );
        }
        final other = await poll.createPoll(sessionBuilder, code, host, 'X?', [
          'X',
          'Y',
        ]);
        await expectLater(
          poll.submitChoices(
            sessionBuilder,
            code,
            cleo.participantToken,
            p.pollId,
            [b, other.options.first.optionId],
          ),
          throwsCp(CampusPulseErrorCode.invalidOption),
        );

        final r = await hostResults(p);
        expect(r.totalVotes, 2, reason: 'two people answered');
        expect(r.options.map((o) => o.votes), [2, 0, 1]);
        expect(r.options.map((o) => o.percentage), [100.0, 0.0, 50.0]);

        final mine = await room.getRoomState(
          sessionBuilder,
          code,
          ada.participantToken,
        );
        expect(mine.viewerAnswered, isTrue);
        expect(mine.viewerVoteOptionIds, [a, c]);
        expect(mine.currentPollTotalVotes, 2);
        final notYet = await room.getRoomState(
          sessionBuilder,
          code,
          cleo.participantToken,
        );
        expect(notYet.viewerAnswered, isFalse);
      });
    });

    group('rating scale', () {
      test('average and distribution', () async {
        final p = await launch(PollKind.rating, options: const []);
        await vote(ada, p, 0); // 1
        await vote(bob, p, 4); // 5
        await vote(cleo, p, 4); // 5
        final r = await hostResults(p);
        expect(r.totalVotes, 3);
        expect(r.average, 3.67);
        expect(r.options.map((o) => o.votes), [1, 0, 0, 0, 2]);
        expect(
          r.options.map((o) => o.percentage).reduce((a, b) => a + b),
          closeTo(100, 0.001),
        );
      });

      test('no answers: no average', () async {
        final p = await launch(PollKind.rating, options: const []);
        expect((await hostResults(p)).average, isNull);
      });
    });

    group('word cloud', () {
      test('answers are normalised and counted together', () async {
        final p = await launch(PollKind.wordCloud, options: const []);
        Future<void> say(JoinResult who, String text) => poll.submitText(
          sessionBuilder,
          code,
          who.participantToken,
          p.pollId,
          text,
        );
        await say(ada, '  Pizza! ');
        await say(bob, 'pizza');
        await say(cleo, '"Sushi   Rolls"');
        final r = await hostResults(p);
        expect(r.totalVotes, 3);
        expect(r.options, isEmpty);
        expect(
          [for (final w in r.words!) '${w.word}:${w.count}'],
          [
            'pizza:2',
            'sushi rolls:1',
          ],
        );
        final state = await room.getRoomState(
          sessionBuilder,
          code,
          ada.participantToken,
        );
        expect(state.viewerAnswered, isTrue);
        expect(state.viewerVoteText, 'pizza');
      });

      test('refuses empty, long and hidden-character answers', () async {
        final p = await launch(PollKind.wordCloud, options: const []);
        for (final bad in [
          '   ',
          '!!!',
          'one two three four',
          'a' * 31,
          'hi\u202Ethere',
        ]) {
          await expectLater(
            poll.submitText(
              sessionBuilder,
              code,
              ada.participantToken,
              p.pollId,
              bad,
            ),
            throwsCp(CampusPulseErrorCode.invalidInput),
            reason: bad,
          );
        }
        expect((await hostResults(p)).totalVotes, 0);
      });
    });

    group('quiz', () {
      bool leaks(PollInfo p) =>
          p.options.any((o) => o.isCorrect != null) ||
          jsonEncode(p.toJson()).contains('isCorrect');

      test('the right answer stays on the server until the reveal', () async {
        final created = await poll.createPoll(
          sessionBuilder,
          code,
          host,
          'Capital of France?',
          ['Lyon', 'Paris', 'Nice'],
          kind: PollKind.quiz,
          correctOption: 1,
        );
        expect(leaks(created), isFalse, reason: 'draft, host view');
        final started = await poll.startPoll(
          sessionBuilder,
          code,
          host,
          created.pollId,
        );
        expect(leaks(started), isFalse, reason: 'started');
        await vote(ada, started, 1);
        final hostState = await room.getRoomState(sessionBuilder, code, host);
        expect(hostState.polls!.any(leaks), isFalse, reason: 'host state');
        expect(leaks(hostState.currentPoll!), isFalse);
        final adaState = await room.getRoomState(
          sessionBuilder,
          code,
          ada.participantToken,
        );
        expect(leaks(adaState.currentPoll!), isFalse, reason: 'participant');
        await poll.endPoll(sessionBuilder, code, host, created.pollId);
        final closed = await room.getRoomState(sessionBuilder, code, host);
        expect(leaks(closed.currentPoll!), isFalse, reason: 'closed');
        final before = await quiz.getLeaderboard(sessionBuilder, code, host);
        expect(before.revealedQuizzes, 0);
        expect(before.entries.every((e) => e.points == 0), isTrue);

        await poll.revealResults(sessionBuilder, code, host, created.pollId);
        final after = await room.getRoomState(
          sessionBuilder,
          code,
          bob.participantToken,
        );
        expect(
          [for (final o in after.currentPoll!.options) o.isCorrect],
          [
            false,
            true,
            false,
          ],
        );
      });

      test('scores from revealed quizzes; ties share a rank', () async {
        final q1 = await launch(PollKind.quiz, correctOption: 2);
        await vote(ada, q1, 2); // right
        await vote(bob, q1, 2); // right
        await vote(cleo, q1, 0); // wrong
        await poll.revealResults(sessionBuilder, code, host, q1.pollId);

        var board = await quiz.getLeaderboard(
          sessionBuilder,
          code,
          cleo.participantToken,
        );
        expect(board.revealedQuizzes, 1);
        expect(
          [
            for (final e in board.entries)
              '${e.nickname}:${e.points}:'
                  '${e.rank}:${e.answered}',
          ],
          ['Ada:1:1:1', 'Bob:1:1:1', 'Cleo:0:3:1'],
        );

        final q2 = await launch(PollKind.quiz, correctOption: 0);
        await vote(bob, q2, 0); // right
        await vote(cleo, q2, 0); // right
        // Not revealed yet: these answers do not count.
        board = await quiz.getLeaderboard(sessionBuilder, code, host);
        expect([for (final e in board.entries) e.points], [1, 1, 0]);

        await poll.revealResults(sessionBuilder, code, host, q2.pollId);
        board = await quiz.getLeaderboard(sessionBuilder, code, host);
        expect(
          [
            for (final e in board.entries)
              '${e.nickname}:${e.points}:'
                  '${e.rank}',
          ],
          ['Bob:2:1', 'Ada:1:2', 'Cleo:1:2'],
        );

        await expectLater(
          poll.revealResults(sessionBuilder, code, host, q2.pollId),
          throwsCp(CampusPulseErrorCode.invalidPollTransition),
          reason: 'a poll is scored once',
        );

        // Choice polls never score.
        final plain = await launch(PollKind.choice);
        await vote(ada, plain, 0);
        await poll.revealResults(sessionBuilder, code, host, plain.pollId);
        board = await quiz.getLeaderboard(sessionBuilder, code, host);
        expect(board.revealedQuizzes, 2);
        expect(board.entries.first.nickname, 'Bob');
        expect(board.entries.firstWhere((e) => e.nickname == 'Ada').points, 1);

        // Removed people leave the board.
        await room.removeParticipant(
          sessionBuilder,
          code,
          host,
          bob.participantId,
        );
        board = await quiz.getLeaderboard(sessionBuilder, code, host);
        expect(
          [for (final e in board.entries) '${e.nickname}:${e.rank}'],
          [
            'Ada:1',
            'Cleo:1',
          ],
        );
      });

      test('only members of the room can read the board', () async {
        final other = await room.createRoom(sessionBuilder, 'Other');
        await expectLater(
          quiz.getLeaderboard(sessionBuilder, code, other.hostToken),
          throwsCp(CampusPulseErrorCode.unauthorized),
        );
        await expectLater(
          quiz.getLeaderboard(sessionBuilder, code, 'not-a-token'),
          throwsCp(CampusPulseErrorCode.unauthorized),
        );
      });
    });
  });

  withServerpod(
    'poll kinds under concurrent answers',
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
        'ten multi-choice answers at once from one person: one counts',
        () async {
          final room = endpoints.room;
          final poll = endpoints.poll;
          final created = await room.createRoom(sessionBuilder, 'Race');
          roomIds.add(created.state.room.roomId);
          final code = created.state.room.roomCode;
          final ada = await room.joinRoom(sessionBuilder, code, 'Ada');
          final p = await poll.launchPoll(
            sessionBuilder,
            code,
            created.hostToken,
            'Which?',
            ['A', 'B', 'C'],
            kind: PollKind.multiChoice,
          );
          final ids = [for (final o in p.options) o.optionId];
          final outcomes = await Future.wait([
            for (var i = 0; i < 10; i++)
              poll
                  .submitChoices(
                    sessionBuilder,
                    code,
                    ada.participantToken,
                    p.pollId,
                    [ids[i % 3], ids[(i + 1) % 3]],
                  )
                  .then(
                    (_) => 'ok',
                    onError: (Object e) =>
                        e is CampusPulseException ? e.code.name : '$e',
                  ),
          ]);
          expect(outcomes.where((o) => o == 'ok'), hasLength(1));
          expect(outcomes.where((o) => o == 'alreadyVoted'), hasLength(9));
          final r = await poll.getPollResults(
            sessionBuilder,
            code,
            created.hostToken,
            p.pollId,
          );
          expect(r.totalVotes, 1);
          expect(
            r.options.fold<int>(0, (a, o) => a + o.votes),
            2,
            reason: 'only the winning answer\'s two picks are stored',
          );
        },
      );
    },
  );
}
