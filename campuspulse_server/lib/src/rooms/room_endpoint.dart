import 'package:serverpod/serverpod.dart';

import '../common/rate_limit.dart';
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
  /// [description] is optional (up to 140 characters).
  ///
  /// Errors: `invalidInput` (name empty or over 60 characters, description
  /// over 140, hidden characters).
  Future<RoomCreated> createRoom(
    Session session,
    String roomName, {
    String? description,
  }) {
    RateLimit.byAddress(session, Limits.createRoom);
    return RoomService.create(session, roomName, description: description);
  }

  /// Public facts about a room (name, status) for the join screen, before
  /// joining. No credential needed: the code is the invitation.
  ///
  /// Errors: `invalidInput` (code format), `roomNotFound`.
  Future<RoomInfo> previewRoom(Session session, String roomCode) {
    RateLimit.byAddress(session, Limits.joinRoom);
    return RoomService.preview(session, roomCode);
  }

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
  ) {
    RateLimit.byAddress(session, Limits.joinRoom);
    return RoomService.join(session, roomCode, nickname);
  }

  /// Current room state from the database, for the host or a participant.
  /// Call it on app start, after reconnecting, and after joining late.
  ///
  /// Errors: `invalidInput`, `roomNotFound`, `unauthorized`.
  Future<RoomState> getRoomState(
    Session session,
    String roomCode,
    String token,
  ) {
    RateLimit.byToken(session, Limits.read, token);
    return RoomService.getState(session, roomCode, token);
  }

  /// Host ends the room. Any active poll is closed and revealed; no further
  /// joins, polls or votes are accepted. Calling it again is harmless.
  ///
  /// Returns the final room state (host view).
  ///
  /// Errors: `roomNotFound`, `unauthorized`, `forbidden`.
  Future<RoomState> endRoom(
    Session session,
    String roomCode,
    String hostToken,
  ) {
    RateLimit.byToken(session, Limits.host, hostToken);
    return RoomService.end(session, roomCode, hostToken);
  }

  /// Live updates for a room, for the host or a participant.
  ///
  /// The first event is always a `snapshot` with the full state; after that,
  /// events arrive as things change. Participants never receive draft polls
  /// or per-option counts before reveal. The stream closes after
  /// `roomEnded`. On reconnect, just call this again: the new snapshot
  /// replaces whatever was missed.
  ///
  /// Errors (before any event): `invalidInput`, `roomNotFound`,
  /// `unauthorized`.
  /// Host only: lock (refuse new joins) or unlock the room. Idempotent.
  /// Errors: `forbidden`, `unauthorized`, `roomNotFound`, `roomEnded`.
  /// Stream: everyone gets `roomUpdated` with the room's new state.
  Future<RoomInfo> setRoomLock(
    Session session,
    String roomCode,
    String hostToken,
    bool locked,
  ) {
    RateLimit.byToken(session, Limits.host, hostToken);
    return RoomService.setLock(session, roomCode, hostToken, locked);
  }

  /// Host only: remove a participant. Their token stops working (calls get
  /// `participantRemoved`), their stream closes, earlier votes stay counted.
  /// Idempotent. Errors: `forbidden`, `unauthorized`, `participantNotFound`.
  /// Stream: everyone gets `participantRemoved` with the new count.
  Future<RoomState> removeParticipant(
    Session session,
    String roomCode,
    String hostToken,
    int participantId,
  ) {
    RateLimit.byToken(session, Limits.host, hostToken);
    return RoomService.removeParticipant(
      session,
      roomCode,
      hostToken,
      participantId,
    );
  }

  Stream<RoomEvent> streamRoom(
    Session session,
    String roomCode,
    String token,
  ) => RoomService.stream(session, roomCode, token);
}
