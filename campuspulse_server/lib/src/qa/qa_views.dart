import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'question_rules.dart';

/// Reads questions and turns them into public views.
abstract final class QaViews {
  /// The questions of [roomId] that the viewer may see, pinned first, then
  /// most upvoted, then oldest. Four queries, whatever the number of
  /// questions.
  static Future<List<QuestionInfo>> forViewer(
    Session session,
    int roomId,
    ViewerRole role,
    int? participantId, {
    Transaction? transaction,
  }) async {
    final all = await Question.db.find(
      session,
      where: (t) => t.roomId.equals(roomId),
      transaction: transaction,
    );
    final visible = [
      for (final q in all)
        if (QuestionRules.visibleTo(q, role, participantId)) q,
    ];
    if (visible.isEmpty) return [];

    final nicknames = {
      for (final p in await Participant.db.find(
        session,
        where: (t) => t.roomId.equals(roomId),
        transaction: transaction,
      ))
        p.id!: p.nickname,
    };
    final counts = await _upvoteCounts(session, roomId, transaction);
    final mine = participantId == null
        ? const <int>{}
        : {
            for (final u in await QuestionUpvote.db.find(
              session,
              where: (t) => t.participantId.equals(participantId),
              transaction: transaction,
            ))
              u.questionId,
          };

    final infos = [
      for (final q in visible)
        toInfo(
          q,
          nicknames[q.authorParticipantId] ?? '',
          counts[q.id!] ?? 0,
          viewerUpvoted: participantId == null ? null : mine.contains(q.id!),
        ),
    ];
    infos.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      if (a.upvotes != b.upvotes) return b.upvotes.compareTo(a.upvotes);
      final byTime = a.createdAt.compareTo(b.createdAt);
      return byTime != 0 ? byTime : a.questionId.compareTo(b.questionId);
    });
    return infos;
  }

  /// One question as everyone sees it (no per-viewer flag).
  static Future<QuestionInfo> one(
    Session session,
    Question q, {
    Transaction? transaction,
  }) async {
    final author = await Participant.db.findById(
      session,
      q.authorParticipantId,
      transaction: transaction,
    );
    final upvotes = await QuestionUpvote.db.count(
      session,
      where: (t) => t.questionId.equals(q.id!),
      transaction: transaction,
    );
    return toInfo(q, author?.nickname ?? '', upvotes);
  }

  static QuestionInfo toInfo(
    Question q,
    String nickname,
    int upvotes, {
    bool? viewerUpvoted,
  }) => QuestionInfo(
    questionId: q.id!,
    authorParticipantId: q.authorParticipantId,
    authorNickname: nickname,
    text: q.text,
    status: q.status,
    pinned: q.pinned,
    upvotes: upvotes,
    createdAt: q.createdAt,
    viewerUpvoted: viewerUpvoted,
  );

  static Future<Map<int, int>> _upvoteCounts(
    Session session,
    int roomId,
    Transaction? transaction,
  ) async {
    final rows = await session.db.unsafeQuery(
      'SELECT u."questionId", COUNT(*) AS "n" FROM "question_upvote" u '
      'JOIN "question" q ON q."id" = u."questionId" '
      'WHERE q."roomId" = @roomId GROUP BY u."questionId"',
      parameters: QueryParameters.named({'roomId': roomId}),
      transaction: transaction,
    );
    return {
      for (final r in rows)
        r.toColumnMap()['questionId'] as int: r.toColumnMap()['n'] as int,
    };
  }
}
