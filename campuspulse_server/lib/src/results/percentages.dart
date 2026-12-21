/// Percentage maths for poll results.
abstract final class Percentages {
  /// Percentages (one decimal) for [votes], in the same order.
  ///
  /// The result always adds up to exactly 100.0 when there is at least one
  /// vote, and is all 0.0 when there are none. Plain rounding cannot promise
  /// that (1/3 each would show 33.3 + 33.3 + 33.3 = 99.9), so this uses the
  /// largest-remainder method on whole tenths of a percent: every option
  /// first gets its rounded-down share, then the leftover tenths go to the
  /// options with the biggest remainders (ties: the earlier option).
  /// Integer arithmetic only, so there is no floating-point drift.
  static List<double> compute(List<int> votes) {
    final total = votes.fold<int>(0, (a, b) => a + b);
    if (total == 0) return List<double>.filled(votes.length, 0.0);

    final tenths = [for (final v in votes) v * 1000 ~/ total];
    var leftover = 1000 - tenths.fold<int>(0, (a, b) => a + b);

    final byRemainder = List<int>.generate(votes.length, (i) => i)
      ..sort((a, b) {
        final byBiggerRemainder = (votes[b] * 1000 % total).compareTo(
          votes[a] * 1000 % total,
        );
        return byBiggerRemainder != 0 ? byBiggerRemainder : a.compareTo(b);
      });
    for (var i = 0; leftover > 0; i++, leftover--) {
      tenths[byRemainder[i]]++;
    }
    return [for (final t in tenths) t / 10];
  }

  /// Share of [people] for each count in [votes] (one decimal, rounded half
  /// up in whole tenths). Used where one person can pick several options,
  /// so the values do not have to add up to 100.
  static List<double> ofPeople(List<int> votes, int people) => [
    for (final v in votes)
      people == 0 ? 0.0 : ((v * 2000 ~/ people) + 1) ~/ 2 / 10,
  ];
}
