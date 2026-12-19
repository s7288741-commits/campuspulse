import '../core/validation/validators.dart';
import '../data/models.dart';

enum QuestionSort { newest, mostUpvoted }

/// Case, spacing and trailing punctuation are ignored when comparing, so
/// "How does X work?" and "how does  x work" count as the same question.
String questionKey(String text) =>
    Validators.normalize(text)
        .toLowerCase()
        .replaceAll(RegExp(r'[?!.\s]+$'), '');

/// Pinned first, then by the chosen order.
List<Question> sortQuestions(List<Question> list, QuestionSort sort) {
  final out = [...list];
  out.sort((a, b) {
    if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
    if (sort == QuestionSort.mostUpvoted) {
      final byVotes = b.upvotes.compareTo(a.upvotes);
      if (byVotes != 0) return byVotes;
    }
    return b.createdAt.compareTo(a.createdAt);
  });
  return out;
}
