import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'percentages.dart';

/// Computes poll results from the votes stored in PostgreSQL.
///
/// Nothing here comes from client state or from stream events: the numbers
/// are always counted from the `vote` table.
abstract final class ResultsService {
  /// Option-wise counts, total and percentages of [poll].
  ///
  /// One grouped SQL query, so the counts are a single consistent snapshot
  /// (never "option A counted now, option B a moment later"). Options with
  /// no votes are included with 0. The total is the sum of the option
  /// counts, so the numbers always agree with each other.
  static Future<PollResults> forPoll(
    Session session,
    PollInfo poll, {
    Transaction? transaction,
  }) async {
    final rows = await session.db.unsafeQuery(
      'SELECT "optionId", COUNT(*) AS "votes" FROM "vote" '
      'WHERE "pollId" = @pollId GROUP BY "optionId"',
      parameters: QueryParameters.named({'pollId': poll.pollId}),
      transaction: transaction,
    );
    final counts = <int, int>{};
    for (final row in rows) {
      final columns = row.toColumnMap();
      counts[columns['optionId'] as int] = columns['votes'] as int;
    }

    final options = [...poll.options]
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    final votes = [for (final o in options) counts[o.optionId] ?? 0];
    final percentages = Percentages.compute(votes);

    return PollResults(
      pollId: poll.pollId,
      totalVotes: votes.fold<int>(0, (a, b) => a + b),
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
}
