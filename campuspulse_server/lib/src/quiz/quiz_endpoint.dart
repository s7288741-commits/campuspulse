import 'package:serverpod/serverpod.dart';

import '../common/rate_limit.dart';
import '../generated/protocol.dart';
import 'quiz_service.dart';

/// Quiz scores. Called from Flutter as `client.quiz.<method>(...)`.
class QuizEndpoint extends Endpoint {
  /// The room's quiz leaderboard: points from revealed quiz polls (1 per
  /// right answer), best first; equal points share a rank. Host or any
  /// participant of the room.
  ///
  /// Errors: `roomNotFound`, `unauthorized`.
  Future<Leaderboard> getLeaderboard(
    Session session,
    String roomCode,
    String token,
  ) {
    RateLimit.byToken(session, Limits.read, token);
    return QuizService.leaderboard(session, roomCode, token);
  }
}
