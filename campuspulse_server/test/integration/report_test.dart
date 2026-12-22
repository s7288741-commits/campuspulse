import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:campuspulse_server/src/report/csv.dart' as cp;
import 'package:campuspulse_server/src/report/report_service.dart';
import 'package:csv/csv.dart' as pkg;
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

/// Reads CSV with an independent parser (package:csv), so the tests do not
/// trust the writer they are checking.
List<List<String>> parse(String content) => pkg.Csv(
  autoDetect: false,
).decode(content).map((r) => r.map((c) => '$c').toList()).toList();

void main() {
  group('CSV writer', () {
    test('quotes commas, quotes and line breaks (RFC 4180)', () {
      expect(cp.Csv.cell('plain'), 'plain');
      expect(cp.Csv.cell('a,b'), '"a,b"');
      expect(cp.Csv.cell('say "hi"'), '"say ""hi"""');
      expect(cp.Csv.cell('two\nlines'), '"two\nlines"');
      expect(cp.Csv.cell(null), '');
      expect(
        cp.Csv.encode([
          ['a', 'b'],
          [1, 2],
        ]),
        'a,b\r\n1,2',
      );
    });

    test('text a spreadsheet would run as a formula is neutralised', () {
      for (final bad in ['=1+1', '+1', '-1+2', '@SUM(A1)', '\tx', '\rx']) {
        expect(cp.Csv.cell(bad), matches(RegExp('^"?\'')), reason: bad);
      }
      expect(cp.Csv.cell('=HYPERLINK("x")'), '"\'=HYPERLINK(""x"")"');
      // Numbers stay numbers, even negative ones.
      expect(cp.Csv.cell(-3), '-3');
      expect(cp.Csv.cell(0), '0');
    });

    test('dates are written in UTC, ISO 8601', () {
      final d = DateTime.utc(2026, 12, 22, 9, 5, 7);
      expect(cp.Csv.cell(d), '2026-12-22T09:05:07.000Z');
      expect(cp.Csv.cell(d.toLocal()), '2026-12-22T09:05:07.000Z');
    });

    test('an independent parser reads back exactly what was written', () {
      final rows = [
        ['nickname', 'response'],
        ['Zoë', 'a, b and "c"'],
        ['Line', 'one\r\ntwo'],
        ['Emoji', '🎉 party'],
        ['Empty', ''],
      ];
      expect(parse(cp.Csv.encode(rows)), rows);
    });
  });

  withServerpod('reports', (sessionBuilder, endpoints) {
    final room = endpoints.room;
    final poll = endpoints.poll;
    final report = endpoints.report;

    late String code;
    late String host;
    late int roomId;
    late JoinResult ada;
    late JoinResult bob;
    late JoinResult cleo;

    setUp(() async {
      final created = await room.createRoom(sessionBuilder, 'Reports');
      code = created.state.room.roomCode;
      roomId = created.state.room.roomId;
      host = created.hostToken;
      ada = await room.joinRoom(sessionBuilder, code, 'Ada');
      bob = await room.joinRoom(sessionBuilder, code, 'Bob');
      cleo = await room.joinRoom(sessionBuilder, code, 'Cleo');
    });

    Future<PollInfo> launch(
      PollKind kind, {
      List<String> options = const ['Red', 'Blue', 'Green'],
      String question = 'Which?',
      int? correctOption,
    }) => poll.launchPoll(
      sessionBuilder,
      code,
      host,
      question,
      options,
      kind: kind,
      correctOption: correctOption,
    );

    Future<void> vote(JoinResult who, PollInfo p, int index) => poll.submitVote(
      sessionBuilder,
      code,
      who.participantToken,
      p.pollId,
      p.options[index].optionId,
    );

    group('access', () {
      test('only the host can read analytics or export', () async {
        await expectLater(
          report.getAnalytics(sessionBuilder, code, ada.participantToken),
          throwsCp(CampusPulseErrorCode.forbidden),
        );
        await expectLater(
          report.exportAnswersCsv(sessionBuilder, code, ada.participantToken),
          throwsCp(CampusPulseErrorCode.forbidden),
        );
        final wrong = 'x' * host.length;
        await expectLater(
          report.exportAnswersCsv(sessionBuilder, code, wrong),
          throwsCp(CampusPulseErrorCode.unauthorized),
        );
        await expectLater(
          report.getAnalytics(sessionBuilder, 'ZZZZZZ', host),
          throwsCp(CampusPulseErrorCode.roomNotFound),
        );
      });

      test("another room's host token is refused", () async {
        final other = await room.createRoom(sessionBuilder, 'Other');
        await expectLater(
          report.exportAnswersCsv(sessionBuilder, code, other.hostToken),
          throwsCp(CampusPulseErrorCode.unauthorized),
        );
      });
    });

    group('answers export', () {
      test('empty room: header only', () async {
        final f = await report.exportAnswersCsv(sessionBuilder, code, host);
        expect(f.rows, 0);
        expect(parse(f.content), [ReportService.answerColumns]);
        expect(
          f.fileName,
          matches(
            RegExp('^campuspulse_${code.toLowerCase()}_answers_\\d{8}\\.csv\$'),
          ),
        );
      });

      test('one row per answer for every kind, from stored data', () async {
        final choice = await launch(PollKind.choice, question: 'Colour?');
        await vote(ada, choice, 0);
        await vote(bob, choice, 1);

        final multi = await launch(PollKind.multiChoice, question: 'Snacks?');
        await poll.submitChoices(
          sessionBuilder,
          code,
          ada.participantToken,
          multi.pollId,
          [multi.options[2].optionId, multi.options[0].optionId],
        );

        final rating = await launch(
          PollKind.rating,
          options: const [],
          question: 'Rate it',
        );
        await vote(cleo, rating, 3); // "4"

        final words = await launch(
          PollKind.wordCloud,
          options: const [],
          question: 'One word?',
        );
        await poll.submitText(
          sessionBuilder,
          code,
          bob.participantToken,
          words.pollId,
          '  Pizza! ',
        );

        // A draft has no answers and does not appear.
        await poll.createPoll(sessionBuilder, code, host, 'Later?', ['a', 'b']);

        final f = await report.exportAnswersCsv(sessionBuilder, code, host);
        final rows = parse(f.content);
        expect(rows.first, ReportService.answerColumns);
        expect(f.rows, 5);
        expect(rows, hasLength(6));

        Map<String, String> row(int i) =>
            Map.fromIterables(ReportService.answerColumns, rows[i]);
        final all = [for (var i = 1; i < rows.length; i++) row(i)];

        for (final r in all) {
          expect(r['room_id'], '$roomId');
          expect(r['room_code'], code);
          expect(DateTime.parse(r['answered_at']!).isUtc, isTrue);
          expect(DateTime.parse(r['poll_started_at']!).isUtc, isTrue);
          expect(r['participant_status'], 'in_room');
          expect(r['quiz_points'], '');
        }
        // Polls in start order, numbered 1..4.
        expect(all.map((r) => r['poll_number']), ['1', '1', '2', '3', '4']);
        expect(all.map((r) => r['poll_type']), [
          'single_choice',
          'single_choice',
          'multiple_choice',
          'rating',
          'word_cloud',
        ]);
        expect(all.map((r) => r['participant_nickname']), [
          'Ada',
          'Bob',
          'Ada',
          'Cleo',
          'Bob',
        ]);
        // Multi picks in the order the host listed the options.
        expect(all.map((r) => r['response']), [
          'Red',
          'Blue',
          'Red; Green',
          '4',
          'pizza',
        ]);
        expect(all[0]['poll_id'], '${choice.pollId}');
        expect(all[2]['question'], 'Snacks?');
      });

      test('quiz points are empty until the reveal, then 1 or 0', () async {
        final q = await launch(
          PollKind.quiz,
          options: const ['Lyon', 'Paris'],
          correctOption: 1,
        );
        await vote(ada, q, 1);
        await vote(bob, q, 0);

        var rows = parse(
          (await report.exportAnswersCsv(sessionBuilder, code, host)).content,
        );
        final pointsCol = ReportService.answerColumns.indexOf('quiz_points');
        expect(rows.skip(1).map((r) => r[pointsCol]), ['', '']);

        await poll.revealResults(sessionBuilder, code, host, q.pollId);
        rows = parse(
          (await report.exportAnswersCsv(sessionBuilder, code, host)).content,
        );
        final nickCol = ReportService.answerColumns.indexOf(
          'participant_nickname',
        );
        expect(
          {for (final r in rows.skip(1)) r[nickCol]: r[pointsCol]},
          {
            'Ada': '1',
            'Bob': '0',
          },
        );
      });

      test('removed people keep their answers, marked as removed', () async {
        final p = await launch(PollKind.choice);
        await vote(bob, p, 0);
        await room.removeParticipant(
          sessionBuilder,
          code,
          host,
          bob.participantId,
        );
        final rows = parse(
          (await report.exportAnswersCsv(sessionBuilder, code, host)).content,
        );
        final status = ReportService.answerColumns.indexOf(
          'participant_status',
        );
        expect(rows, hasLength(2));
        expect(rows[1][status], 'removed');
      });

      test("another room's answers never appear", () async {
        final other = await room.createRoom(sessionBuilder, 'Other');
        final otherCode = other.state.room.roomCode;
        final zed = await room.joinRoom(sessionBuilder, otherCode, 'Zed');
        final op = await poll.launchPoll(
          sessionBuilder,
          otherCode,
          other.hostToken,
          'Elsewhere?',
          ['a', 'b'],
        );
        await poll.submitVote(
          sessionBuilder,
          otherCode,
          zed.participantToken,
          op.pollId,
          op.options[0].optionId,
        );
        final f = await report.exportAnswersCsv(sessionBuilder, code, host);
        expect(f.rows, 0);
        expect(f.content, isNot(contains('Zed')));
      });
    });

    group('analytics', () {
      test('empty room: nothing invented', () async {
        final a = await report.getAnalytics(sessionBuilder, code, host);
        expect(a.roomId, roomId);
        expect(a.joined, 3);
        expect(a.removed, 0);
        expect(a.answeredAtLeastOne, 0);
        expect(a.polls, isEmpty);
        expect(a.totalAnswers, 0);
        expect(a.answersPerPerson, [3]);
      });

      test('counts come from stored polls and answers', () async {
        final p1 = await launch(PollKind.choice, question: 'First?');
        await vote(ada, p1, 0);
        await vote(bob, p1, 1);
        await poll.revealResults(sessionBuilder, code, host, p1.pollId);
        final p2 = await launch(PollKind.choice, question: 'Second?');
        await vote(ada, p2, 2);
        await poll.createPoll(sessionBuilder, code, host, 'Draft?', ['a', 'b']);
        await room.removeParticipant(
          sessionBuilder,
          code,
          host,
          cleo.participantId,
        );

        final a = await report.getAnalytics(sessionBuilder, code, host);
        expect(a.joined, 3);
        expect(a.removed, 1);
        expect(a.answeredAtLeastOne, 2);
        expect(a.totalAnswers, 3);
        // Cleo answered 0 polls, Bob 1, Ada 2.
        expect(a.answersPerPerson, [1, 1, 1]);
        expect(a.polls.map((p) => p.question), ['First?', 'Second?']);
        expect(a.polls.map((p) => p.number), [1, 2]);
        expect(a.polls.map((p) => p.answered), [2, 1]);
        // Cleo was removed while poll 2 ran and had not answered it, so she
        // leaves its response-rate base (rule from removeParticipant).
        expect(a.polls.map((p) => p.eligible), [3, 2]);
        expect(a.polls.map((p) => p.status), [
          PollStatus.revealed,
          // Launching the second poll does not touch the first; the second
          // is still running.
          PollStatus.active,
        ]);
      });
    });
  });
}
