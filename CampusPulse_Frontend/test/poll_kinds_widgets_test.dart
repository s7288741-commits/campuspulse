import 'package:campuspulse_frontend/core/widgets/widgets.dart';
import 'package:campuspulse_frontend/data/models.dart';
import 'package:campuspulse_frontend/features/host/poll_results_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

Poll _poll(
  PollKind kind, {
  List<PollOption> options = const [],
  int? total,
  double? average,
  List<WordCount> words = const [],
  PollStatus status = PollStatus.revealed,
}) => Poll(
  id: '1',
  roomId: 'r',
  question: 'Q?',
  options: options,
  status: status,
  createdAt: DateTime(2030),
  kind: kind,
  reportedTotal: total,
  average: average,
  words: words,
);

Future<void> _show(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('word clouds have no options, and that is not a crash', () {
    final p = _poll(
      PollKind.wordCloud,
      total: 3,
      words: const [WordCount('pizza', 2), WordCount('sushi', 1)],
    );
    expect(p.totalVotes, 3);
    expect(p.leading, isNull);
    expect(p.leaders, isEmpty);
    expect(resultHeadline(p), 'pizza');
    expect(p.answerLabel('pizza'), '\u201cpizza\u201d');
  });

  test('host headline card: right label per kind, never past a list end', () {
    // The word cloud case used to throw "Bad state: No element".
    expect(
      winnerLabels(
        _poll(
          PollKind.wordCloud,
          total: 3,
          words: const [WordCount('pizza', 2), WordCount('sushi', 1)],
        ),
      ),
      ('TOP WORD', '2 people'),
    );
    expect(
      winnerLabels(
        _poll(
          PollKind.wordCloud,
          total: 1,
          words: const [WordCount('pizza', 1)],
        ),
      ),
      ('TOP WORD', '1 person'),
    );
    expect(winnerLabels(_poll(PollKind.wordCloud, total: 2)), (
      'TOP WORD',
      null,
    ));
    expect(
      winnerLabels(
        _poll(
          PollKind.quiz,
          options: const [
            PollOption(id: 'a', label: 'Lyon', votes: 1),
            PollOption(id: 'b', label: 'Paris', votes: 3, isCorrect: true),
          ],
        ),
      ),
      ('RIGHT ANSWER', '75% right'),
    );
    // Before the reveal the server sends no right answer: nothing to show.
    expect(
      winnerLabels(
        _poll(
          PollKind.quiz,
          status: PollStatus.live,
          options: const [
            PollOption(id: 'a', label: 'Lyon', votes: 1),
            PollOption(id: 'b', label: 'Paris', votes: 1),
          ],
        ),
      ),
      ('ANSWERS ARE HIDDEN', null),
    );
    expect(
      winnerLabels(
        _poll(
          PollKind.rating,
          average: 4.5,
          options: const [
            PollOption(id: '1', label: '1'),
            PollOption(id: '5', label: '5', votes: 2),
          ],
        ),
      ),
      ('AVERAGE RATING', null),
    );
    expect(
      winnerLabels(
        _poll(
          PollKind.choice,
          options: const [
            PollOption(id: 'a', label: 'A', votes: 1),
            PollOption(id: 'b', label: 'B', votes: 1),
          ],
        ),
      ),
      ('LEADING · TIED', '50%'),
    );
    expect(
      winnerLabels(
        _poll(
          PollKind.choice,
          options: const [
            PollOption(id: 'a', label: 'A', votes: 3),
            PollOption(id: 'b', label: 'B', votes: 1),
          ],
        ),
      ),
      ('LEADING ANSWER', '75%'),
    );
    expect(
      winnerLabels(
        _poll(
          PollKind.choice,
          options: const [PollOption(id: 'a', label: 'A')],
        ),
      ),
      ('LEADING ANSWER', null),
    );
  });

  test('multiple answers: people, not picks; labels joined', () {
    final p = _poll(
      PollKind.multiChoice,
      total: 2,
      options: const [
        PollOption(id: 'a', label: 'Tea', votes: 2),
        PollOption(id: 'b', label: 'Coffee'),
        PollOption(id: 'c', label: 'Juice', votes: 1),
      ],
    );
    expect(p.totalVotes, 2);
    expect(p.share(p.options[0]), 1.0);
    expect(p.answerLabel('a,c'), 'Tea, Juice');
    expect(answerIds(p, 'a,c'), {'a', 'c'});
    expect(resultsNote(p), contains('more than 100%'));
  });

  test('quiz: gold goes to the right answer once revealed', () {
    final hidden = _poll(
      PollKind.quiz,
      status: PollStatus.closed,
      options: const [
        PollOption(id: 'a', label: 'Lyon', votes: 3),
        PollOption(id: 'b', label: 'Paris', votes: 1),
      ],
    );
    expect(hidden.correctOption, isNull);
    expect(highlightedOptions(hidden), {'a'}, reason: 'most votes until then');
    expect(resultsNote(hidden), contains('when the host reveals'));
    final shown = _poll(
      PollKind.quiz,
      options: const [
        PollOption(id: 'a', label: 'Lyon', votes: 3, isCorrect: false),
        PollOption(id: 'b', label: 'Paris', votes: 1, isCorrect: true),
      ],
    );
    expect(highlightedOptions(shown), {'b'});
    expect(resultHeadline(shown), 'Answer: Paris');
  });

  testWidgets('results render for every kind', (tester) async {
    await _show(
      tester,
      ResultsRows(
        poll: _poll(
          PollKind.rating,
          average: 4.5,
          options: const [
            PollOption(id: '1', label: '1'),
            PollOption(id: '5', label: '5', votes: 2),
          ],
        ),
      ),
    );
    expect(find.text('Average 4.5 on a scale of 1 to 5'), findsOneWidget);

    await _show(
      tester,
      ResultsRows(
        poll: _poll(
          PollKind.wordCloud,
          total: 3,
          words: const [WordCount('pizza', 2), WordCount('sushi', 1)],
        ),
        myOptionId: 'sushi',
      ),
    );
    expect(find.text('pizza'), findsOneWidget);
    expect(find.text('sushi'), findsOneWidget);
    expect(find.bySemanticsLabel('pizza, 2 people'), findsOneWidget);

    await _show(
      tester,
      ResultsRows(
        poll: _poll(
          PollKind.quiz,
          options: const [
            PollOption(id: 'a', label: 'Lyon', votes: 3, isCorrect: false),
            PollOption(id: 'b', label: 'Paris', votes: 1, isCorrect: true),
          ],
        ),
        myOptionId: 'b',
      ),
    );
    expect(find.text('RIGHT ANSWER'), findsOneWidget);
    expect(find.text('YOUR VOTE'), findsOneWidget);

    await _show(
      tester,
      ResultsBarChart(
        poll: _poll(PollKind.wordCloud, total: 0, status: PollStatus.live),
      ),
    );
    expect(find.text('No answers yet.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });
}
