import 'package:serverpod/serverpod.dart';

import '../common/room_access.dart';
import '../generated/protocol.dart';

/// Quiz leaderboard, computed from the points stored on votes.
///
/// Points are written only by the server, when a quiz poll is revealed
/// (see `PollService.reveal`). Nothing a client sends is ever a score.
abstract final class QuizService {
  /// Everyone still in the room with their points from revealed quiz polls,
  /// best first. Equal points share a rank (1, 1, 3) and are listed by
  /// nickname. People removed by the host are not listed. Any member of the
  /// room may read it; it shows points only, never anyone's answers.
  static Future<Leaderboard> leaderboard(
    Session session,
    String roomCode,
    String token,
  ) async {
    final access = await Access.member(session, roomCode, token);
    final roomId = access.room.id!;
    final rows = await session.db.unsafeQuery(
      'SELECT p."id", p."nickname", '
      'COALESCE(SUM(v."points"), 0) AS "points", '
      'COUNT(v."id") AS "answered" '
      'FROM "participant" AS p '
      'LEFT JOIN "vote" AS v '
      'ON v."participantId" = p."id" AND v."points" IS NOT NULL '
      'WHERE p."roomId" = @roomId AND p."removedAt" IS NULL '
      'GROUP BY p."id", p."nickname" '
      'ORDER BY "points" DESC, LOWER(p."nickname") ASC, p."id" ASC',
      parameters: QueryParameters.named({'roomId': roomId}),
    );
    final revealed = await Poll.db.count(
      session,
      where: (t) =>
          t.roomId.equals(roomId) &
          t.kind.equals(PollKind.quiz) &
          t.status.equals(PollStatus.revealed),
    );

    final entries = <LeaderboardEntry>[];
    for (var i = 0; i < rows.length; i++) {
      final c = rows[i].toColumnMap();
      final points = int.parse('${c['points']}');
      final rank = i > 0 && entries[i - 1].points == points
          ? entries[i - 1].rank
          : i + 1;
      entries.add(
        LeaderboardEntry(
          participantId: c['id'] as int,
          nickname: c['nickname'] as String,
          points: points,
          answered: c['answered'] as int,
          rank: rank,
        ),
      );
    }
    return Leaderboard(
      roomId: roomId,
      revealedQuizzes: revealed,
      entries: entries,
    );
  }
}
