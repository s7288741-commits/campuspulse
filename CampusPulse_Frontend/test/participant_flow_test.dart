import 'dart:io';

import 'package:campuspulse_frontend/app.dart';
import 'package:campuspulse_frontend/core/router/app_router.dart';
import 'package:campuspulse_frontend/core/router/routes.dart';
import 'package:campuspulse_frontend/core/widgets/widgets.dart';
import 'package:campuspulse_frontend/data/export/pdf_text_images.dart';
import 'package:campuspulse_frontend/data/models.dart';
import 'package:campuspulse_frontend/domain/analytics.dart';
import 'package:campuspulse_frontend/domain/pdf_report.dart';
import 'package:campuspulse_frontend/state/session_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

Poll _poll(
  String id,
  PollKind kind, {
  List<PollOption> options = const [],
  int? total,
  List<WordCount> words = const [],
  PollStatus status = PollStatus.revealed,
  String roomId = 'room-1',
  String question = 'Q?',
}) => Poll(
  id: id,
  roomId: roomId,
  question: question,
  options: options,
  status: status,
  createdAt: DateTime(2030),
  kind: kind,
  reportedTotal: total,
  words: words,
);

const _mumbai = PollOption(id: 'm', label: 'Mumbai', votes: 2);
const _delhi = PollOption(id: 'd', label: 'New Delhi', isCorrect: true);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('What a participant is told about their answer', () {
    test('quiz: the right answer, never "the room chose"', () {
      final p = _poll('1', PollKind.quiz, options: const [_mumbai, _delhi]);
      expect(resultEyebrow(p), 'THE RIGHT ANSWER');
      expect(
        myResultLine(p, 'm'),
        'Not this time: you answered Mumbai. 0 points.',
      );
      expect(myResultLine(p, 'd'), 'Correct! You get 1 point.');
      expect(myResultLine(p, null), 'You didn\u2019t answer this one.');
    });

    test('several answers and word clouds count as answered', () {
      final multi = _poll(
        '1',
        PollKind.multiChoice,
        total: 1,
        options: const [
          PollOption(id: '10', label: 'Tea', votes: 1),
          PollOption(id: '1', label: 'Milk'),
          PollOption(id: '11', label: 'Coffee', votes: 1),
        ],
      );
      expect(myResultLine(multi, '10,11'), 'You picked Tea, Coffee.');
      expect(
        myResultLine(
          _poll(
            '2',
            PollKind.wordCloud,
            total: 1,
            words: const [WordCount('pizza', 1)],
          ),
          'Pizza',
        ),
        'You answered \u201cPizza\u201d.',
      );
    });

    test('single choice: with the room, alone, or in a tie', () {
      const a = PollOption(id: 'a', label: 'A', votes: 2);
      const b = PollOption(id: 'b', label: 'B', votes: 1);
      final won = _poll('1', PollKind.choice, options: const [a, b]);
      expect(myResultLine(won, 'a'), 'You voted A, with the room.');
      expect(myResultLine(won, 'b'), 'You voted B.');
      final tie = _poll(
        '2',
        PollKind.choice,
        options: const [
          a,
          PollOption(id: 'c', label: 'C', votes: 2),
        ],
      );
      expect(resultEyebrow(tie), 'IT\u2019S A TIE');
      expect(myResultLine(tie, 'a'), 'You voted A, one of the top answers.');
    });
  });

  group('Moving to the next poll', () {
    Future<ProviderContainer> open(WidgetTester tester, String path) async {
      tester.view.physicalSize = const Size(1600, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // As in widget_test.dart: the wide test font overflows where the real
      // fonts do not; real layout is checked in the browser.
      final onError = FlutterError.onError;
      FlutterError.onError = (details) {
        if (details.exceptionAsString().contains('overflowed')) return;
        onError?.call(details);
      };
      addTearDown(() => FlutterError.onError = onError);
      final c = ProviderContainer();
      addTearDown(c.dispose);
      c.read(pollsProvider.notifier).replaceRoom('room-1', [
        _poll(
          'old',
          PollKind.choice,
          options: const [PollOption(id: 'a', label: 'A', votes: 1)],
        ),
      ]);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: c, child: const CampusPulseApp()),
      );
      // The landing page clears any earlier session, so join after it.
      await tester.pump(const Duration(seconds: 1));
      final me = c.read(participantsProvider.notifier).add('room-1', 'Zed');
      c.read(currentParticipantIdProvider.notifier).set(me.id);
      c.read(currentRoomIdProvider.notifier).set('room-1');
      c.read(roleProvider.notifier).set(UserRole.participant);
      c.read(routerProvider).go(path);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      return c;
    }

    String at(ProviderContainer c) =>
        c.read(routerProvider).routeInformationProvider.value.uri.path;

    Poll live(String id) => _poll(
      id,
      PollKind.choice,
      status: PollStatus.live,
      question: 'Next one $id?',
      options: const [
        PollOption(id: 'x', label: 'X'),
        PollOption(id: 'y', label: 'Y'),
      ],
    );

    testWidgets('results screen follows the host to a new poll', (t) async {
      final c = await open(t, AppRoutes.participantResults('old'));
      expect(at(c), AppRoutes.participantResults('old'));
      c.read(pollsProvider.notifier).upsert(live('new'));
      await t.pump();
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(at(c), AppRoutes.participantPoll('new'));
      expect(find.text('Next one new?'), findsOneWidget);

      // Straight from one voting screen to the next, twice.
      c.read(pollsProvider.notifier)
        ..setStatus('new', PollStatus.closed)
        ..upsert(live('third'));
      await t.pump();
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(at(c), AppRoutes.participantPoll('third'));
      expect(find.text('Next one third?'), findsOneWidget);
      await t.pump(const Duration(seconds: 5));
    });

    testWidgets('someone who did not vote sees the revealed results', (
      t,
    ) async {
      final c = await open(t, AppRoutes.participantResults('old'));
      c.read(pollsProvider.notifier).upsert(live('new'));
      await t.pump();
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(at(c), AppRoutes.participantPoll('new'));
      c.read(pollsProvider.notifier).setStatus('new', PollStatus.revealed);
      await t.pump();
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(at(c), AppRoutes.participantResults('new'));
      expect(find.text('You didn\u2019t answer this one.'), findsOneWidget);
      await t.pump(const Duration(seconds: 5));
    });

    testWidgets('Q&A is not interrupted, but says a poll is open', (t) async {
      final c = await open(t, AppRoutes.participantQa('room-1'));
      expect(find.textContaining('A poll is open'), findsNothing);
      c.read(pollsProvider.notifier).upsert(live('new'));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(at(c), AppRoutes.participantQa('room-1'));
      expect(find.text('A poll is open: Next one new?'), findsOneWidget);
      await t.tap(find.text('Answer'));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(at(c), AppRoutes.participantPoll('new'));
      await t.pump(const Duration(seconds: 5));
    });
  });

  testWidgets('a rating chart is labelled with its numbers', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ResultsBarChart(
            poll: _poll(
              '1',
              PollKind.rating,
              options: const [
                PollOption(id: 'a', label: '7', votes: 1),
                PollOption(id: 'b', label: '8'),
                PollOption(id: 'c', label: '9'),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    for (final n in ['7', '8', '9']) {
      expect(find.text(n), findsOneWidget);
    }
    expect(find.text('A'), findsNothing);
  });

  testWidgets('a blocked clipboard shows the text to copy by hand', (t) async {
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => call.method == 'Clipboard.setData'
          ? throw PlatformException(code: 'copy_fail')
          : null,
    );
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    late BuildContext context;
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    final copied = copyOrShow(context, 'ABC123');
    await t.pumpAndSettle();
    expect(find.text('Copy it by hand'), findsOneWidget);
    expect(find.text('ABC123'), findsOneWidget);
    await t.tap(find.text('Close'));
    await t.pumpAndSettle();
    expect(await copied, isFalse);
  });

  test('the top answer names every answer in a tie', () {
    Poll choice(List<int> votes) => _poll(
      '1',
      PollKind.choice,
      total: votes.fold<int>(0, (a, b) => a + b),
      options: [
        for (final (i, v) in votes.indexed)
          PollOption(id: '$i', label: 'O$i', votes: v),
      ],
    );
    expect(choice([1, 2]).topAnswer, 'O1');
    expect(choice([2, 2, 1]).topAnswer, 'O0 & O1 (tie)');
    expect(choice([1, 1, 1, 1]).topAnswer, '4 answers tied');
    expect(choice([0, 0]).topAnswer, isNull);
    Poll cloud(List<WordCount> words) =>
        _poll('1', PollKind.wordCloud, total: 3, words: words);
    expect(
      cloud(const [WordCount('a', 1), WordCount('b', 1)]).topAnswer,
      'a & b (tie)',
    );
    expect(cloud(const []).topAnswer, isNull);
  });

  testWidgets('PDF: word clouds and Hindi are in the report', (t) async {
    final words = _poll(
      '1',
      PollKind.wordCloud,
      total: 3,
      question: 'आज का दिन कैसा रहा? (Marathi: आजचा दिवस कसा होता?)',
      words: const [WordCount('pizza', 2), WordCount('क्षत्रिय शिक्षण', 1)],
    );
    expect(
      [for (final r in PdfReport.answerRows(words)) (r.label, r.votes)],
      [('pizza', 2), ('क्षत्रिय शिक्षण', 1)],
    );
    final analytics = analyticsFromServer(
      joined: 4,
      answeredAtLeastOne: 3,
      answersPerPerson: [1, 3],
      polls: [(poll: words, answered: 3, eligible: 4)],
    );
    expect(PdfReport.topAnswer(analytics.pollStats.single), 'pizza');
    final painted = <String>[];
    final pdf = await t.runAsync(
      () => PdfReport.build(
        room: Room(
          id: '1',
          name: 'विज्ञान मंडळ',
          code: 'ABC234',
          description: '',
          status: RoomStatus.live,
          createdAt: DateTime(2030),
        ),
        analytics: analytics,
        date: DateTime(2030, 3, 4),
        slug: 'x',
        demo: false,
        painter: (text, {required size, required maxWidth, maxLines}) {
          painted.add(text);
          return paintPdfText(
            text,
            size: size,
            maxWidth: maxWidth,
            maxLines: maxLines,
          );
        },
      ),
    );
    expect(
      painted,
      containsAll(['विज्ञान मंडळ', words.question, 'क्षत्रिय शिक्षण']),
    );
    expect(painted, isNot(contains('pizza')), reason: 'plain text stays text');
    // For a look at the page: PDF_OUT=/tmp/x.pdf flutter test ...
    final out = Platform.environment['PDF_OUT'];
    if (out != null) File(out).writeAsBytesSync(pdf!.bytes);
  });
}
