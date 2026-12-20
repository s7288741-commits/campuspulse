import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';
import '../core/validation/validators.dart';
import '../data/mock/mock_data.dart';
import '../data/models.dart';
import '../domain/qa.dart';

enum QuestionSubmitResult { accepted, invalid, duplicate, tooManyPending }

/// Audience questions for every room.
/// MOCK: persisted by the backend later; moderation is host-only there.
class QuestionsNotifier extends Notifier<List<Question>> {
  static const maxPendingPerPerson = 3;
  static const maxPinned = 3;

  @override
  List<Question> build() => AppConfig.isLive ? const [] : MockData.questions();

  QuestionSubmitResult submit({
    required String roomId,
    required String authorId,
    required String nickname,
    required String text,
  }) {
    if (Validators.question(text) != null) return QuestionSubmitResult.invalid;
    final key = questionKey(text);
    final inRoom = state.where((q) => q.roomId == roomId);
    // Rejected questions may be asked again, everything else is a duplicate.
    if (inRoom.any(
      (q) => q.status != QuestionStatus.rejected && questionKey(q.text) == key,
    )) {
      return QuestionSubmitResult.duplicate;
    }
    final pending = inRoom
        .where(
          (q) => q.authorId == authorId && q.status == QuestionStatus.pending,
        )
        .length;
    if (pending >= maxPendingPerPerson) {
      return QuestionSubmitResult.tooManyPending;
    }
    state = [
      Question(
        id: 'q-${DateTime.now().microsecondsSinceEpoch}',
        roomId: roomId,
        authorId: authorId,
        authorNickname: nickname,
        text: Validators.normalize(text),
        status: QuestionStatus.pending,
        createdAt: DateTime.now(),
      ),
      ...state,
    ];
    return QuestionSubmitResult.accepted;
  }

  Question? byId(String id) {
    for (final q in state) {
      if (q.id == id) return q;
    }
    return null;
  }

  void _update(String id, Question Function(Question) change) {
    state = [for (final q in state) q.id == id ? change(q) : q];
  }

  void approve(String id) {
    final q = byId(id);
    if (q == null || q.isPublic) return;
    _update(id, (q) => q.copyWith(status: QuestionStatus.approved));
  }

  void reject(String id) {
    final q = byId(id);
    if (q == null || q.status != QuestionStatus.pending) return;
    _update(id, (q) => q.copyWith(status: QuestionStatus.rejected));
  }

  /// Takes a public question out of view (and unpins it).
  void hide(String id) {
    final q = byId(id);
    if (q == null || !q.isPublic) return;
    _update(
      id,
      (q) => q.copyWith(status: QuestionStatus.hidden, pinned: false),
    );
  }

  void markAnswered(String id) {
    final q = byId(id);
    if (q == null || !q.isPublic) return;
    _update(id, (q) => q.copyWith(status: QuestionStatus.answered));
  }

  /// Pins or unpins a public question. Returns false when the pin limit is
  /// reached or the question is not public.
  bool togglePin(String id) {
    final q = byId(id);
    if (q == null || !q.isPublic) return false;
    if (!q.pinned) {
      final pinned = state
          .where((o) => o.roomId == q.roomId && o.pinned)
          .length;
      if (pinned >= maxPinned) return false;
    }
    _update(id, (q) => q.copyWith(pinned: !q.pinned));
    return true;
  }

  /// Live mode: adds or replaces a question sent by the server.
  void upsert(Question question) {
    state = byId(question.id) == null
        ? [question, ...state]
        : [for (final q in state) q.id == question.id ? question : q];
  }

  /// Live mode: a question this device may no longer see.
  void remove(String id) {
    state = [
      for (final q in state)
        if (q.id != id) q,
    ];
  }

  /// Live mode: every question this device may see in one room.
  void replaceRoom(String roomId, List<Question> questions) {
    state = [
      ...questions,
      for (final q in state)
        if (q.roomId != roomId) q,
    ];
  }

  /// One upvote per person per question. Returns false for a repeat, for
  /// your own question, or for a question others cannot see.
  bool upvote(String id, String participantId) {
    final q = byId(id);
    if (q == null || !q.isPublic) return false;
    if (q.authorId == participantId || q.upvoterIds.contains(participantId)) {
      return false;
    }
    _update(
      id,
      (q) => q.copyWith(upvoterIds: {...q.upvoterIds, participantId}),
    );
    return true;
  }
}

final questionsProvider = NotifierProvider<QuestionsNotifier, List<Question>>(
  QuestionsNotifier.new,
);

/// Every question in a room (host moderation view).
final roomQuestionsProvider = Provider.family<List<Question>, String>(
  (ref, roomId) => [
    for (final q in ref.watch(questionsProvider))
      if (q.roomId == roomId) q,
  ],
);

/// What participants may see: approved and answered questions only.
final publicQuestionsProvider = Provider.family<List<Question>, String>(
  (ref, roomId) => [
    for (final q in ref.watch(roomQuestionsProvider(roomId)))
      if (q.isPublic) q,
  ],
);

/// Questions waiting for the host.
final pendingQuestionCountProvider = Provider.family<int, String>(
  (ref, roomId) => ref
      .watch(roomQuestionsProvider(roomId))
      .where((q) => q.status == QuestionStatus.pending)
      .length,
);

/// Rooms where the host switched the leaderboard off.
class LeaderboardOffNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void setEnabled(String roomId, bool enabled) {
    state = enabled
        ? {
            for (final r in state)
              if (r != roomId) r,
          }
        : {...state, roomId};
  }
}

final leaderboardOffProvider =
    NotifierProvider<LeaderboardOffNotifier, Set<String>>(
      LeaderboardOffNotifier.new,
    );
