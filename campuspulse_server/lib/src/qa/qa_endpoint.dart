import 'package:serverpod/serverpod.dart';

import '../common/rate_limit.dart';
import '../generated/protocol.dart';
import 'qa_service.dart';

/// Audience Q&A. Called from Flutter as `client.qa.<method>(...)`.
class QaEndpoint extends Endpoint {
  /// Participant asks a question (8-200 characters). It starts `pending`;
  /// only the host and the author see it until the host approves it.
  ///
  /// Errors: `invalidInput`, `duplicateQuestion`, `tooManyPending` (3 already
  /// waiting), `roomEnded`, `roomNotFound`, `unauthorized`, `forbidden`
  /// (host token).
  Future<QuestionInfo> submitQuestion(
    Session session,
    String roomCode,
    String participantToken,
    String text,
  ) {
    RateLimit.byToken(session, Limits.question, participantToken);
    return QaService.submit(session, roomCode, participantToken, text);
  }

  /// Questions the caller may see: the host sees all; a participant sees
  /// approved and answered questions plus their own. Pinned first, then most
  /// upvoted, then oldest. Works in an ended room too.
  ///
  /// Errors: `roomNotFound`, `unauthorized`.
  Future<List<QuestionInfo>> listQuestions(
    Session session,
    String roomCode,
    String token,
  ) {
    RateLimit.byToken(session, Limits.read, token);
    return QaService.list(session, roomCode, token);
  }

  /// Participant upvotes a public question of someone else, once.
  ///
  /// Errors: `questionNotFound` (also for questions the caller may not see),
  /// `ownQuestion`, `alreadyUpvoted`, `roomEnded`, `unauthorized`,
  /// `forbidden` (host token).
  Future<QuestionInfo> upvoteQuestion(
    Session session,
    String roomCode,
    String participantToken,
    int questionId,
  ) {
    RateLimit.byToken(session, Limits.question, participantToken);
    return QaService.upvote(session, roomCode, participantToken, questionId);
  }

  /// Host moderates a question. See [QuestionAction] for what is allowed.
  ///
  /// Errors: `invalidModeration`, `pinLimitReached`, `questionNotFound`,
  /// `roomEnded`, `unauthorized`, `forbidden`.
  Future<QuestionInfo> moderateQuestion(
    Session session,
    String roomCode,
    String hostToken,
    int questionId,
    QuestionAction action,
  ) {
    RateLimit.byToken(session, Limits.host, hostToken);
    return QaService.moderate(session, roomCode, hostToken, questionId, action);
  }
}
