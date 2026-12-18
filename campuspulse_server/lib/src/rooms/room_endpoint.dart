import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'room_service.dart';

/// Room lifecycle. Called from Flutter as `client.room.<method>(...)`.
///
/// Every method either returns its result or throws [CampusPulseException]
/// with a [CampusPulseErrorCode]. Credentials (tokens) are passed as plain
/// parameters; Serverpod does not log endpoint parameters.
class RoomEndpoint extends Endpoint {
  /// Creates a room in `waiting` state.
  ///
  /// No credential needed. Returns the room and a **host token**, the only
  /// proof of being the host: store it on the host device.
  ///
  /// Errors: `invalidInput` (name empty or over 60 characters).
  Future<RoomCreated> createRoom(Session session, String roomName) =>
      RoomService.create(session, roomName);

  /// Joins a room as a participant. The room code acts as the invitation.
  ///
  /// Returns a **participant token** (store it: it is needed to vote and to
  /// reconnect) and the current room state.
  ///
  /// Errors: `invalidInput`, `roomNotFound`, `roomEnded`, `nicknameTaken`.
  Future<JoinResult> joinRoom(
    Session session,
    String roomCode,
    String nickname,
  ) => RoomService.join(session, roomCode, nickname);

  /// Current room state from the database, for the host or a participant.
  /// Call it on app start, after reconnecting, and after joining late.
  ///
  /// Errors: `invalidInput`, `roomNotFound`, `unauthorized`.
  Future<RoomState> getRoomState(
    Session session,
    String roomCode,
    String token,
  ) => RoomService.getState(session, roomCode, token);
}
