import 'package:serverpod/serverpod.dart';
import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:test/test.dart';

/// Expects a [CampusPulseException] carrying exactly [code].
Matcher throwsCp(CampusPulseErrorCode code) => throwsA(
  isA<CampusPulseException>().having((e) => e.code, 'code', code),
);

/// Sets an existing room's status directly in the database (for tests of
/// states that later phases reach through endpoints).
Future<void> setRoomStatus(
  Session session,
  int roomId,
  RoomStatus status,
) async {
  final row = await Room.db.findById(session, roomId);
  await Room.db.updateRow(session, row!.copyWith(status: status));
}

/// Sets an existing poll's status directly in the database.
Future<void> setPollStatus(
  Session session,
  int pollId,
  PollStatus status, {
  DateTime? revealedAt,
}) async {
  final row = await Poll.db.findById(session, pollId);
  await Poll.db.updateRow(
    session,
    row!.copyWith(status: status, revealedAt: revealedAt),
  );
}
