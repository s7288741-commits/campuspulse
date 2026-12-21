import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'percentages.dart';

/// Computes poll results from the votes stored in PostgreSQL.
///
/// Nothing here comes from client state or from stream events: the numbers
/// are always counted from the `vote` and `vote_choice` tables, each poll
/// in one SQL statement, so they are a single consistent snapshot (never
/// "option A counted now, option B a moment later").
abstract final class ResultsService {
  static const maxWords = 50;

  static Future<PollResults> forPoll(
    Session session,
    PollInfo poll, {
    Transaction? transaction,
  }) => switch (poll.kind) {
    PollKind.multiChoice => _multiChoice(session, poll, transaction),
    PollKind.wordCloud => _wordCloud(session, poll, transaction),
    PollKind.choice ||
    PollKind.rating ||
    PollKind.quiz => _singleChoice(session, poll, transaction),
  };

  /// One option per person. The total is the sum of the option counts, so
  /// the numbers always agree with each other; percentages add up to 100.
  /// Rating polls also get the mean of the chosen numbers.
  static Future<PollResults> _singleChoice(
    Session session,
    PollInfo poll,
    Transaction? tx,
  ) async {
    final counts = await _counts(
      session,
      'SELECT "optionId", COUNT(*) AS "n" FROM "vote" '
      'WHERE "pollId" = @pollId AND "optionId" IS NOT NULL '
      'GROUP BY "optionId"',
      poll.pollId,
      tx,
    );
    final options = _sorted(poll);
    final votes = [for (final o in options) counts[o.optionId] ?? 0];
    final total = votes.fold<int>(0, (a, b) => a + b);
    double? average;
    if (poll.kind == PollKind.rating && total > 0) {
      var sum = 0;
      for (var i = 0; i < options.length; i++) {
        sum += int.parse(options[i].optionText) * votes[i];
      }
      average = (sum * 100 / total).round() / 100;
    }
    return _results(
      poll,
      options,
      votes,
      total,
      Percentages.compute(votes),
      average: average,
    );
  }

  /// One or more options per person. The total is the number of people who
  /// answered (one row with a null option id in the same query), and each
  /// percentage is the share of those people who picked that option.
  static Future<PollResults> _multiChoice(
    Session session,
    PollInfo poll,
    Transaction? tx,
  ) async {
    final counts = await _counts(
      session,
      'SELECT "optionId", COUNT(*) AS "n" FROM "vote_choice" '
      'WHERE "pollId" = @pollId GROUP BY "optionId" '
      'UNION ALL '
      'SELECT NULL, COUNT(*) FROM "vote" WHERE "pollId" = @pollId',
      poll.pollId,
      tx,
    );
    final options = _sorted(poll);
    final votes = [for (final o in options) counts[o.optionId] ?? 0];
    final people = counts[null] ?? 0;
    return _results(
      poll,
      options,
      votes,
      people,
      Percentages.ofPeople(votes, people),
    );
  }

  /// The [maxWords] most given answers (most first, then alphabetical) and
  /// the number of people who answered, from one statement: the window sum
  /// runs over every answer before LIMIT cuts the list.
  static Future<PollResults> _wordCloud(
    Session session,
    PollInfo poll,
    Transaction? tx,
  ) async {
    final rows = await session.db.unsafeQuery(
      'SELECT "text", COUNT(*) AS "n", SUM(COUNT(*)) OVER () AS "total" '
      'FROM "vote" WHERE "pollId" = @pollId AND "text" IS NOT NULL '
      'GROUP BY "text" ORDER BY "n" DESC, "text" ASC LIMIT $maxWords',
      parameters: QueryParameters.named({'pollId': poll.pollId}),
      transaction: tx,
    );
    var total = 0;
    final words = <WordCount>[];
    for (final row in rows) {
      final c = row.toColumnMap();
      total = int.parse('${c['total']}');
      words.add(WordCount(word: c['text'] as String, count: c['n'] as int));
    }
    return PollResults(
      pollId: poll.pollId,
      totalVotes: total,
      options: const [],
      words: words,
    );
  }

  static Future<Map<int?, int>> _counts(
    Session session,
    String sql,
    int pollId,
    Transaction? tx,
  ) async {
    final rows = await session.db.unsafeQuery(
      sql,
      parameters: QueryParameters.named({'pollId': pollId}),
      transaction: tx,
    );
    return {
      for (final row in rows)
        row.toColumnMap()['optionId'] as int?: row.toColumnMap()['n'] as int,
    };
  }

  static List<PollOptionInfo> _sorted(PollInfo poll) =>
      [...poll.options]
        ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

  static PollResults _results(
    PollInfo poll,
    List<PollOptionInfo> options,
    List<int> votes,
    int total,
    List<double> percentages, {
    double? average,
  }) => PollResults(
    pollId: poll.pollId,
    totalVotes: total,
    average: average,
    options: [
      for (var i = 0; i < options.length; i++)
        OptionResult(
          optionId: options[i].optionId,
          optionText: options[i].optionText,
          displayOrder: options[i].displayOrder,
          votes: votes[i],
          percentage: percentages[i],
        ),
    ],
  );
}
