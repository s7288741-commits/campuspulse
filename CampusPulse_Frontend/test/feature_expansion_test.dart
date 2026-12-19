import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campuspulse_frontend/app.dart';
import 'package:campuspulse_frontend/core/router/app_router.dart';
import 'package:campuspulse_frontend/core/router/routes.dart';
import 'package:campuspulse_frontend/data/models.dart';
import 'package:campuspulse_frontend/domain/analytics.dart';
import 'package:campuspulse_frontend/domain/csv_export.dart';
import 'package:campuspulse_frontend/domain/engagement.dart';
import 'package:campuspulse_frontend/domain/pdf_report.dart';
import 'package:campuspulse_frontend/domain/qa.dart';
import 'package:campuspulse_frontend/state/actions.dart';
import 'package:campuspulse_frontend/state/insight_providers.dart';
import 'package:campuspulse_frontend/state/qa_providers.dart';
import 'package:campuspulse_frontend/state/session_providers.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// A throwaway widget that exposes a [WidgetRef] so actions can be tested.
Future<WidgetRef> _ref(WidgetTester tester, ProviderContainer container) async {
  late WidgetRef ref;
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: Consumer(
        builder: (context, r, _) {
          ref = r;
          return const SizedBox();
        },
      ),
    ),
  );
  return ref;
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('Timer', () {
    final t0 = DateTime(2030, 1, 1, 12);

    test('remaining time comes from the end instant, not a counter', () {
      final timer = PollTimer.start(60000, t0);
      expect(timer.remainingMs(t0), 60000);
      expect(timer.remainingMs(t0.add(const Duration(seconds: 45))), 15000);
      expect(timer.isExpired(t0.add(const Duration(seconds: 59))), isFalse);
      expect(timer.isExpired(t0.add(const Duration(seconds: 60))), isTrue);
      // Never negative, never above the duration (clock skew).
      expect(timer.remainingMs(t0.add(const Duration(hours: 1))), 0);
      expect(timer.remainingMs(t0.subtract(const Duration(hours: 1))), 60000);
    });

    test('pause freezes the time and resume continues from it', () {
      final running = PollTimer.start(60000, t0);
      final paused = running.pause(t0.add(const Duration(seconds: 20)));
      expect(paused.isPaused, isTrue);
      expect(paused.remainingMs(t0.add(const Duration(hours: 5))), 40000);
      expect(paused.isExpired(t0.add(const Duration(hours: 5))), isFalse);
      final later = t0.add(const Duration(minutes: 10));
      final resumed = paused.resume(later);
      expect(resumed.isPaused, isFalse);
      expect(resumed.remainingMs(later), 40000);
      expect(resumed.isExpired(later.add(const Duration(seconds: 41))), isTrue);
    });

    test('a device with a wrong clock still agrees with the server', () {
      // Device thinks it is 5 minutes ahead of the server.
      final server = t0;
      final device = t0.add(const Duration(minutes: 5));
      final clock = ServerClock.sync(server, device);
      expect(clock.offset, const Duration(minutes: -5));
      final timer = PollTimer.start(60000, server);
      final serverView = timer.remainingMs(server);
      final deviceView = timer.remainingMs(device.add(clock.offset));
      expect(deviceView, serverView);
    });

    testWidgets('votes after expiry or during a pause are rejected', (
      tester,
    ) async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final ref = await _ref(tester, c);

      final poll = launchPoll(
        ref,
        roomId: 'room-1',
        question: 'Timed question?',
        options: ['A', 'B'],
        durationSeconds: 30,
      )!;
      expect(poll.timer, isNotNull);
      final a = poll.options.first.id;

      // Paused: no voting.
      pauseTimer(ref, poll.id);
      expect(
        submitVote(ref, poll: poll, optionId: a, participantId: 'p-0'),
        VoteResult.paused,
      );
      resumeTimer(ref, poll.id);

      // Jump the server clock past the end.
      c
          .read(serverClockProvider.notifier)
          .sync(DateTime.now().add(const Duration(minutes: 2)));
      expect(
        submitVote(ref, poll: poll, optionId: a, participantId: 'p-1'),
        VoteResult.closed,
      );
      final after = c.read(pollsProvider.notifier).byId(poll.id)!;
      expect(after.status, PollStatus.closed);
      expect(after.totalVotes, 0);
      expect(c.read(ballotsProvider)[poll.id], isNull);
    });

    testWidgets('closeExpiredPolls closes only polls that ran out', (
      tester,
    ) async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final ref = await _ref(tester, c);
      final timed = launchPoll(
        ref,
        roomId: 'room-1',
        question: 'Short one?',
        options: ['A', 'B'],
        durationSeconds: 10,
      )!;
      closeExpiredPolls(ref);
      expect(
        c.read(pollsProvider.notifier).byId(timed.id)!.status,
        PollStatus.live,
      );
      c
          .read(serverClockProvider.notifier)
          .sync(DateTime.now().add(const Duration(seconds: 11)));
      closeExpiredPolls(ref);
      expect(
        c.read(pollsProvider.notifier).byId(timed.id)!.status,
        PollStatus.closed,
      );
    });

    testWidgets('invalid durations are refused and reveal works after close', (
      tester,
    ) async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final ref = await _ref(tester, c);
      for (final bad in [0, 5, 9, 3601, -1]) {
        expect(
          launchPoll(
            ref,
            roomId: 'room-1',
            question: 'Question?',
            options: ['A', 'B'],
            durationSeconds: bad,
          ),
          isNull,
          reason: '$bad',
        );
      }
      final p = launchPoll(
        ref,
        roomId: 'room-1',
        question: 'Question?',
        options: ['A', 'B'],
      )!;
      endPoll(ref, p.id);
      expect(
        c.read(pollsProvider.notifier).byId(p.id)!.status,
        PollStatus.closed,
      );
      revealResults(ref, p.id);
      expect(
        c.read(pollsProvider.notifier).byId(p.id)!.status,
        PollStatus.revealed,
      );
    });
  });

  group('Q&A', () {
    ProviderContainer make() {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      return c;
    }

    QuestionSubmitResult ask(
      ProviderContainer c,
      String text, {
      String who = 'p-3',
    }) => c
        .read(questionsProvider.notifier)
        .submit(roomId: 'room-1', authorId: who, nickname: 'Test', text: text);

    test('valid questions start pending', () {
      final c = make();
      expect(
        ask(c, 'How does hot reload work?'),
        QuestionSubmitResult.accepted,
      );
      final q = c.read(questionsProvider).first;
      expect(q.status, QuestionStatus.pending);
      expect(
        c.read(publicQuestionsProvider('room-1')).any((x) => x.id == q.id),
        isFalse,
      );
    });

    test('input validation', () {
      final c = make();
      expect(ask(c, ''), QuestionSubmitResult.invalid);
      expect(ask(c, 'short'), QuestionSubmitResult.invalid);
      expect(ask(c, 'a' * 201), QuestionSubmitResult.invalid);
      expect(ask(c, 'Hidden\u202Echars here ok'), QuestionSubmitResult.invalid);
    });

    test('duplicates are caught across case, spacing and punctuation', () {
      final c = make();
      expect(
        ask(c, 'When do we ship the build?'),
        QuestionSubmitResult.accepted,
      );
      expect(
        ask(c, 'when do we  ship the build'),
        QuestionSubmitResult.duplicate,
      );
      // Even someone else asking the same thing, or matching an approved one.
      expect(
        ask(c, 'Can we get the slides after the session?', who: 'p-9'),
        QuestionSubmitResult.duplicate,
      );
      expect(questionKey('A  B?!'), questionKey('a b'));
    });

    test('at most three pending questions per person', () {
      final c = make();
      for (final t in [
        'First question here',
        'Second question here',
        'Third question here',
      ]) {
        expect(ask(c, t, who: 'p-11'), QuestionSubmitResult.accepted);
      }
      expect(
        ask(c, 'Fourth question here', who: 'p-11'),
        QuestionSubmitResult.tooManyPending,
      );
      expect(
        ask(c, 'Fourth question here', who: 'p-10'),
        QuestionSubmitResult.accepted,
      );
    });

    test(
      'upvotes: once per person, never your own, only visible questions',
      () {
        final c = make();
        final n = c.read(questionsProvider.notifier);
        // q-3 is approved, by p-7, with 4 upvoters (p-0, p-1, p-9, p-11).
        expect(n.upvote('q-3', 'p-5'), isTrue);
        expect(n.upvote('q-3', 'p-5'), isFalse);
        expect(n.upvote('q-3', 'p-0'), isFalse); // already upvoted in the seed
        expect(n.upvote('q-3', 'p-7'), isFalse); // own question
        expect(n.byId('q-3')!.upvotes, 5);
        expect(n.upvote('q-4', 'p-5'), isFalse); // pending
        expect(n.upvote('q-6', 'p-5'), isFalse); // hidden
      },
    );

    test('moderation transitions and pin limit', () {
      final c = make();
      final n = c.read(questionsProvider.notifier);
      n.approve('q-4');
      expect(n.byId('q-4')!.status, QuestionStatus.approved);
      n.markAnswered('q-4');
      expect(n.byId('q-4')!.status, QuestionStatus.answered);
      n.reject('q-5');
      expect(n.byId('q-5')!.status, QuestionStatus.rejected);
      // Only pending can be rejected; rejected can be approved anyway.
      n.reject('q-3');
      expect(n.byId('q-3')!.status, QuestionStatus.approved);

      // q-1 is already pinned. Pin two more, the fourth is refused.
      expect(n.togglePin('q-2'), isTrue);
      expect(n.togglePin('q-3'), isTrue);
      expect(n.togglePin('q-4'), isFalse);
      expect(n.togglePin('q-5'), isFalse); // not public
      // Hiding unpins.
      n.hide('q-3');
      expect(n.byId('q-3')!.pinned, isFalse);
      expect(n.byId('q-3')!.status, QuestionStatus.hidden);
      expect(n.togglePin('q-4'), isTrue);
    });

    test('sorting keeps pinned first, then newest or most upvoted', () {
      final c = make();
      final all = c.read(publicQuestionsProvider('room-1'));
      final top = sortQuestions(all, QuestionSort.mostUpvoted);
      expect(top.first.pinned, isTrue);
      final rest = top.skip(1).toList();
      for (var i = 1; i < rest.length; i++) {
        expect(rest[i - 1].upvotes >= rest[i].upvotes, isTrue);
      }
      final newest = sortQuestions(all, QuestionSort.newest).skip(1).toList();
      for (var i = 1; i < newest.length; i++) {
        expect(!newest[i - 1].createdAt.isBefore(newest[i].createdAt), isTrue);
      }
    });

    testWidgets('an ended room is read-only', (tester) async {
      final c = make();
      final ref = await _ref(tester, c);
      c.read(roomsProvider.notifier).setStatus('room-1', RoomStatus.ended);
      final me = c.read(participantsProvider).first;
      expect(
        submitQuestion(
          ref,
          roomId: 'room-1',
          me: me,
          text: 'Anything left to ask?',
        ),
        isNull,
      );
      final q = c.read(questionsProvider.notifier).byId('q-4')!;
      expect(moderateQuestion(ref, q, ModerationAction.approve), isFalse);
      expect(
        upvoteQuestion(
          ref,
          c.read(questionsProvider.notifier).byId('q-3')!,
          me,
        ),
        isFalse,
      );
      expect(
        c.read(questionsProvider.notifier).byId('q-4')!.status,
        QuestionStatus.pending,
      );
    });
  });

  group('Leaderboard', () {
    List<LeaderboardEntry> build(ProviderContainer c, {String? pollId}) =>
        c.read(leaderboardProvider((roomId: 'room-1', pollId: pollId)));

    test('points follow the published rules', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final board = build(c);
      LeaderboardEntry who(String id) =>
          board.firstWhere((e) => e.participantId == id);
      // p-0: answered both polls (20), chose the top answer once (5), streak (+2).
      expect(who('p-0').points, 27);
      expect(who('p-0').streak, 2);
      expect(who('p-0').majorityHits, 1);
      // p-1 has two approved questions (+10) and the same answers otherwise.
      expect(who('p-1').questionPoints, 10);
      expect(who('p-1').points, 37);
      expect(who('p-1').rank, 1);
      // p-10 only answered the second poll and chose its top answer.
      expect(who('p-10').points, 15);
      expect(who('p-10').pollsAnswered, 1);
    });

    test('ranking is deterministic and ties share a rank', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final a = build(c);
      final b = build(c);
      expect(
        [for (final e in a) '${e.rank}:${e.participantId}:${e.points}'],
        [for (final e in b) '${e.rank}:${e.participantId}:${e.points}'],
      );
      for (var i = 1; i < a.length; i++) {
        expect(a[i - 1].points >= a[i].points, isTrue);
        if (a[i - 1].points == a[i].points) {
          expect(a[i].rank, a[i - 1].rank);
        } else {
          expect(a[i].rank, i + 1);
        }
      }
      expect(a.first.rank, 1);
    });

    test('a single poll ranks only that poll', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final board = build(c, pollId: 'poll-0');
      expect(board.firstWhere((e) => e.participantId == 'p-7').points, 15);
      expect(board.firstWhere((e) => e.participantId == 'p-0').points, 10);
      expect(board.every((e) => e.streak <= 1), isTrue);
    });

    test('repeat votes and question spam do not earn extra points', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final before = build(c)
          .firstWhere((e) => e.participantId == 'p-2')
          .points;
      final ballots = c.read(ballotsProvider.notifier);
      expect(ballots.record('poll-0', 'p-2', 'o-2'), isFalse);
      expect(ballots.record('poll-m1', 'p-2', 'm-1'), isFalse);
      expect(
        build(c).firstWhere((e) => e.participantId == 'p-2').points,
        before,
      );

      // Many approved questions still count at most three times.
      final n = c.read(questionsProvider.notifier);
      for (var i = 0; i < 6; i++) {
        n.submit(
          roomId: 'room-1',
          authorId: 'p-2',
          nickname: 'x',
          text: 'Distinct question number $i?',
        );
        n.approve(c.read(questionsProvider).first.id);
      }
      final after = build(c).firstWhere((e) => e.participantId == 'p-2');
      expect(
        after.questionPoints,
        EngagementRules.question * EngagementRules.questionCap,
      );
    });

    test('empty inputs', () {
      expect(
        computeLeaderboard(participants: [], polls: [], ballots: {}),
        isEmpty,
      );
      final someone = Participant(
        id: 'x',
        roomId: 'r',
        nickname: 'Solo',
        joinedAt: DateTime(2030),
      );
      final board = computeLeaderboard(
        participants: [someone],
        polls: [],
        ballots: {},
      );
      expect(board.single.points, 0);
      expect(board.single.rank, 1);
    });

    test('rank movement compares with the poll before the latest', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final board = build(c);
      // After only poll m1, p-9 (Testing, minority) had 10 points; p-0 had 15.
      // The latest poll lifts p-9 (Evening, majority) so it cannot move down.
      expect(
        board.firstWhere((e) => e.participantId == 'p-9').movement >= 0,
        isTrue,
      );
      expect(board.every((e) => e.movement.abs() < board.length), isTrue);
    });
  });

  group('Analytics', () {
    test('sample session numbers', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final a = c.read(sessionAnalyticsProvider('room-1'));
      expect(a.totalParticipants, 12);
      expect(a.totalPolls, 2);
      expect(a.totalVotes, 22);
      expect(a.avgResponseRate, closeTo((10 / 12 + 1) / 2, 0.0001));
      expect(a.engagementRate, 1);
      expect(a.answersPerParticipant, [0, 2, 10]);
      expect(a.pollStats.first.number, 1);
      expect(a.pollStats.first.poll.id, 'poll-m1');
      expect(a.pollStats.first.unanswered, 2);
    });

    test('empty session gives zeros, not invented values', () {
      final a = computeAnalytics(participants: [], polls: [], ballots: {});
      expect(a.isEmpty, isTrue);
      expect(a.totalVotes, 0);
      expect(a.avgResponseRate, 0);
      expect(a.engagementRate, 0);
      expect(a.answersPerParticipant, [0]);
    });
  });

  group('CSV export', () {
    final room = Room(
      id: 'r',
      name: 'Dev, "Night"',
      code: 'ABC123',
      status: RoomStatus.live,
      createdAt: DateTime(2030),
    );

    test('escapes commas, quotes and line breaks', () {
      expect(CsvExport.cell('plain'), 'plain');
      expect(CsvExport.cell('a,b'), '"a,b"');
      expect(CsvExport.cell('say "hi"'), '"say ""hi"""');
      expect(CsvExport.cell('two\nlines'), '"two\nlines"');
      expect(CsvExport.cell(null), '');
    });

    test('blocks spreadsheet formula injection', () {
      for (final bad in ['=1+1', '+SUM(A1)', '-2+3', '@cmd', '\tx']) {
        expect(
          CsvExport.cell(bad).startsWith("'") ||
              CsvExport.cell(bad).startsWith('"\''),
          isTrue,
          reason: bad,
        );
      }
    });

    test('empty data produces a header only and reports zero rows', () {
      final a = computeAnalytics(participants: [], polls: [], ballots: {});
      final session = CsvExport.sessionAnalytics(room, a, DateTime(2030, 3, 4));
      expect(session.isEmpty, isTrue);
      expect(session.content.split('\r\n').length, 1);
      expect(
        session.content.startsWith('room_name,room_code,poll_number'),
        isTrue,
      );
      expect(CsvExport.sessionSummary(room, a, DateTime(2030)).isEmpty, isTrue);
      expect(
        CsvExport.pollResults(room, a.pollStats, DateTime(2030)).isEmpty,
        isTrue,
      );
    });

    test('rows, headers and file names for real data', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final r = c.read(roomsProvider.notifier).byId('room-1')!;
      final a = c.read(sessionAnalyticsProvider('room-1'));
      final date = DateTime(2030, 3, 4);

      final session = CsvExport.sessionAnalytics(r, a, date);
      expect(session.rows, 2);
      expect(
        session.name,
        'campuspulse_programming-workshop_gth7k2_session-analytics_20300304.csv',
      );
      final lines = session.content.split('\r\n');
      expect(lines.length, 3);
      expect(lines[1], contains('Which topic should we cover first?'));
      expect(lines[1], contains('83.3')); // 10 of 12

      final results = CsvExport.pollResults(r, a.pollStats, date);
      expect(results.rows, 6); // 3 options x 2 polls
      expect(results.content.split('\r\n').length, 7);
      expect(results.content, contains('Widgets'));
      expect(results.content, contains('50.0')); // 5 of 10

      final summary = CsvExport.sessionSummary(r, a, date);
      expect(summary.content, contains('total_votes,22'));
      expect(summary.content.startsWith('metric,value'), isTrue);
    });

    test('participant-typed text cannot become a formula', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final n = c.read(pollsProvider.notifier);
      n.create(
        roomId: 'room-1',
        question: '=HYPERLINK("x")',
        options: ['+1', '-1'],
      );
      final a = c.read(sessionAnalyticsProvider('room-1'));
      final r = c.read(roomsProvider.notifier).byId('room-1')!;
      final csv = CsvExport.pollResults(r, a.pollStats, DateTime(2030));
      expect(csv.content, isNot(contains(',=HYPERLINK')));
      expect(csv.content, contains("'=HYPERLINK"));
    });
  });

  group('PDF report', () {
    test('builds a valid PDF with a clear file name', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final r = c.read(roomsProvider.notifier).byId('room-1')!;
      final a = c.read(sessionAnalyticsProvider('room-1'));
      final pdf = await PdfReport.build(
        room: r,
        analytics: a,
        date: DateTime(2030, 3, 4),
        slug: CsvExport.slug(r.name),
      );
      expect(String.fromCharCodes(pdf.bytes.take(5)), '%PDF-');
      expect(pdf.bytes.length, greaterThan(1000));
      expect(
        pdf.name,
        'campuspulse_programming-workshop_gth7k2_session-report_20300304.pdf',
      );
    });

    test('text outside Latin-1 is replaced rather than crashing', () {
      expect(PdfReport.safe('Caf\u00e9 \u4f60\u597d'), 'Caf\u00e9 ??');
      expect(PdfReport.safe('a\u0000b'), 'a?b');
    });
  });

  group('Screens', () {
    testWidgets('every new screen renders and links back to the room', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1600, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final onError = FlutterError.onError;
      FlutterError.onError = (details) {
        if (details.exceptionAsString().contains('overflowed')) return;
        onError?.call(details);
      };
      addTearDown(() => FlutterError.onError = onError);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const CampusPulseApp(),
        ),
      );
      final router = container.read(routerProvider);
      String path() => router.routerDelegate.currentConfiguration.uri.path;
      Future<void> go(String p) async {
        router.go(p);
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pump(const Duration(milliseconds: 700));
      }

      // Host side.
      container.read(roleProvider.notifier).set(UserRole.host);
      for (final route in [
        AppRoutes.hostQa('room-1'),
        AppRoutes.hostLeaderboard('room-1'),
        AppRoutes.hostAnalytics('room-1'),
      ]) {
        await go(route);
        expect(path(), route);
      }
      await go(AppRoutes.hostQa('room-1'));
      expect(find.text('Questions'), findsOneWidget);
      expect(find.text('Approve'), findsWidgets);
      await go(AppRoutes.hostAnalytics('room-1'));
      expect(find.text('Export data'), findsOneWidget);

      // Participant side needs a joined participant, so a stranger is stopped.
      container.read(roleProvider.notifier).set(UserRole.participant);
      await go(AppRoutes.participantQa('room-1'));
      expect(find.text('Session expired'), findsOneWidget);

      final me = container
          .read(participantsProvider.notifier)
          .add('room-1', 'Maya');
      container.read(currentParticipantIdProvider.notifier).set(me.id);
      await go(AppRoutes.participantQa('room-1'));
      expect(find.text('Ask the host'), findsOneWidget);
      await go(AppRoutes.participantLeaderboard('room-1'));
      expect(find.text('Leaderboard'), findsWidgets);

      // Participants never get host controls on these pages.
      expect(find.text('Approve'), findsNothing);
      expect(find.text('Export data'), findsNothing);
    });

    testWidgets('live polls tab and the ended-room summary', (tester) async {
      tester.view.physicalSize = const Size(1600, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final onError = FlutterError.onError;
      FlutterError.onError = (details) {
        if (details.exceptionAsString().contains('overflowed')) return;
        onError?.call(details);
      };
      addTearDown(() => FlutterError.onError = onError);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const CampusPulseApp(),
        ),
      );
      final router = container.read(routerProvider);
      Future<void> go(String p) async {
        router.go(p);
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pump(const Duration(milliseconds: 700));
      }

      container.read(roleProvider.notifier).set(UserRole.host);
      await go(AppRoutes.hostPolls('room-1'));
      expect(find.text('Live polls'), findsWidgets);
      expect(find.text('No poll is live'), findsOneWidget);
      expect(find.text('WAITING TO BE REVEALED'), findsOneWidget);

      // Before the room ends there is no summary card.
      await go(AppRoutes.hostRoom('room-1'));
      expect(find.text('SESSION COMPLETE'), findsNothing);

      container
          .read(roomsProvider.notifier)
          .setStatus('room-1', RoomStatus.ended);
      await go(AppRoutes.hostRoom('room-1'));
      expect(find.text('SESSION COMPLETE'), findsOneWidget);
      expect(find.text('View analytics'), findsOneWidget);
      expect(find.text('Export data'), findsWidgets);
    });
  });
}
