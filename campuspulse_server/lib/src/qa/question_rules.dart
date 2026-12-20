import '../common/errors.dart';
import '../generated/protocol.dart';

/// Q&A rules that need no database: duplicate keys, visibility and the
/// moderation state machine.
abstract final class QuestionRules {
  static const minLength = 8;
  static const maxLength = 200;
  static const maxPendingPerParticipant = 3;
  static const maxPinnedPerRoom = 3;

  static final RegExp _spaces = RegExp(r'\s+');
  static final RegExp _trailingPunctuation = RegExp(r'[?!.]+$');

  /// "What time is lunch??" and "what  time is LUNCH" are the same question.
  static String key(String text) => text
      .toLowerCase()
      .replaceAll(_spaces, ' ')
      .trim()
      .replaceAll(_trailingPunctuation, '')
      .trim();

  static bool isPublic(QuestionStatus s) =>
      s == QuestionStatus.approved || s == QuestionStatus.answered;

  /// Rejected and hidden questions do not block someone asking it again.
  static bool countsForDuplicates(QuestionStatus s) =>
      s != QuestionStatus.rejected && s != QuestionStatus.hidden;

  /// Whether a viewer may see [q]: the host sees all, a participant sees
  /// public questions and their own.
  static bool visibleTo(Question q, ViewerRole role, int? participantId) =>
      role == ViewerRole.host ||
      isPublic(q.status) ||
      q.authorParticipantId == participantId;

  /// The question after [action], or an error if it is not allowed.
  /// [pinnedInRoom] is only used for `pin`.
  static Question apply(
    Question q,
    QuestionAction action,
    DateTime now, {
    int pinnedInRoom = 0,
  }) {
    Question to(QuestionStatus status, {bool? pinned}) => q.copyWith(
      status: status,
      pinned: pinned ?? q.pinned,
      moderatedAt: now,
    );
    Never refuse(String why) => throw cpError(
      CampusPulseErrorCode.invalidModeration,
      '$why (the question is ${q.status.name}).',
    );

    switch (action) {
      case QuestionAction.approve:
        if (q.status == QuestionStatus.pending ||
            q.status == QuestionStatus.rejected ||
            q.status == QuestionStatus.hidden) {
          return to(QuestionStatus.approved, pinned: false);
        }
        refuse('Only a pending, rejected or hidden question can be approved');
      case QuestionAction.reject:
        if (q.status == QuestionStatus.pending) {
          return to(QuestionStatus.rejected);
        }
        refuse('Only a pending question can be rejected');
      case QuestionAction.answer:
        if (q.status == QuestionStatus.approved) {
          return to(QuestionStatus.answered);
        }
        refuse('Only an approved question can be marked answered');
      case QuestionAction.hideQuestion:
        if (isPublic(q.status)) return to(QuestionStatus.hidden, pinned: false);
        refuse('Only a public question can be hidden');
      case QuestionAction.pin:
        if (!isPublic(q.status)) refuse('Only a public question can be pinned');
        if (q.pinned) refuse('This question is already pinned');
        if (pinnedInRoom >= maxPinnedPerRoom) {
          throw cpError(
            CampusPulseErrorCode.pinLimitReached,
            'At most $maxPinnedPerRoom questions can be pinned. Unpin one first.',
          );
        }
        return to(q.status, pinned: true);
      case QuestionAction.unpin:
        if (!q.pinned) refuse('This question is not pinned');
        return to(q.status, pinned: false);
    }
  }
}
