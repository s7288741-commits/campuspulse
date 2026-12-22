import 'package:serverpod/serverpod.dart';

import '../common/rate_limit.dart';
import '../generated/protocol.dart';
import 'report_service.dart';

/// Host-only reports. Called from Flutter as `client.report.<method>(...)`.
class ReportEndpoint extends Endpoint {
  /// Session analytics from stored rows: who joined, who answered, and each
  /// started poll's response rate.
  ///
  /// Errors: `roomNotFound`, `unauthorized`, `forbidden` (participant token).
  Future<RoomAnalytics> getAnalytics(
    Session session,
    String roomCode,
    String hostToken,
  ) {
    RateLimit.byToken(session, Limits.report, hostToken);
    return ReportService.analytics(session, roomCode, hostToken);
  }

  /// Every answer in the room as CSV, one row per answer: room id and
  /// code, poll id, number and type, question, nickname, whether the
  /// person is still in the room, the answer, quiz points (empty until a
  /// quiz is revealed) and UTC timestamps.
  ///
  /// Errors: `roomNotFound`, `unauthorized`, `forbidden` (participant token).
  Future<CsvFile> exportAnswersCsv(
    Session session,
    String roomCode,
    String hostToken,
  ) {
    RateLimit.byToken(session, Limits.report, hostToken);
    return ReportService.answersCsv(session, roomCode, hostToken);
  }
}
