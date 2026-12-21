import '../common/errors.dart';
import '../common/validation.dart';
import '../generated/protocol.dart';

/// What a new poll asks for, checked: its kind and its options.
///
/// Every input rule for a kind lives here, so `createPoll` and `launchPoll`
/// accept exactly the same polls.
class PollShape {
  PollShape._(this.kind, this.options, this.correctIndex);

  final PollKind kind;

  /// Option texts in display order (empty for a word cloud).
  final List<String> options;

  /// Quiz only: index of the right answer in [options].
  final int? correctIndex;

  static const ratingLowest = 0;
  static const ratingHighest = 10;

  /// Checks the input for [kind] (choice when null) and builds the shape.
  ///
  /// - choice, multiChoice: 2-6 options, as before.
  /// - quiz: 2-6 options and [correctOption], the index of the right one.
  /// - rating: no options; the scale runs from [ratingMin] (default 1) to
  ///   [ratingMax] (default 5), within 0-10, at least two points. The
  ///   server writes the options ("1", "2", ...).
  /// - wordCloud: no options.
  static PollShape from({
    PollKind? kind,
    required List<String> options,
    int? correctOption,
    int? ratingMin,
    int? ratingMax,
  }) {
    final k = kind ?? PollKind.choice;
    if (k != PollKind.quiz && correctOption != null) {
      throw _invalid('Only a quiz poll has a correct answer.');
    }
    if (k != PollKind.rating && (ratingMin != null || ratingMax != null)) {
      throw _invalid('Only a rating poll has a scale.');
    }
    switch (k) {
      case PollKind.choice || PollKind.multiChoice:
        return PollShape._(k, Validate.options(options), null);
      case PollKind.quiz:
        final clean = Validate.options(options);
        if (correctOption == null ||
            correctOption < 0 ||
            correctOption >= clean.length) {
          throw _invalid('Mark which option is the correct answer.');
        }
        return PollShape._(k, clean, correctOption);
      case PollKind.rating:
        if (options.isNotEmpty) {
          throw _invalid('A rating poll takes a scale, not options.');
        }
        final low = ratingMin ?? 1;
        final high = ratingMax ?? 5;
        if (low < ratingLowest || high > ratingHighest || high <= low) {
          throw _invalid(
            'A rating scale runs from $ratingLowest to $ratingHighest and '
            'needs at least two points.',
          );
        }
        return PollShape._(k, [for (var v = low; v <= high; v++) '$v'], null);
      case PollKind.wordCloud:
        if (options.isNotEmpty) {
          throw _invalid('A word cloud poll has no options.');
        }
        return PollShape._(k, const [], null);
    }
  }

  static CampusPulseException _invalid(String message) =>
      cpError(CampusPulseErrorCode.invalidInput, message);
}
