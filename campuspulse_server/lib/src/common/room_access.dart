import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'errors.dart';
import 'tokens.dart';
import 'validation.dart';

/// Who is calling, as proven by their token, for one specific room.
class RoomAccess {
  RoomAccess._(this.room, this.role, this.participant);

  final Room room;
  final ViewerRole role;

  /// Set when [role] is [ViewerRole.participant].
  final Participant? participant;
}

/// Authorization for every room-scoped operation.
///
/// Identity always comes from the token; ids sent by the client are never
/// trusted as identity. The room is looked up by its code, and the token
/// must belong to *that* room, so a valid token from room A is rejected
/// in room B.
abstract final class Access {
  /// Finds a room by its (normalised) code, or throws `roomNotFound`.
  static Future<Room> findRoom(Session session, String roomCode) async {
    final code = Validate.roomCode(roomCode);
    final room = await Room.db.findFirstRow(
      session,
      where: (t) => t.roomCode.equals(code),
    );
    if (room == null) {
      throw cpError(
        CampusPulseErrorCode.roomNotFound,
        'No room found for code $code.',
      );
    }
    return room;
  }

  /// The host or a participant of this room. Otherwise `unauthorized`.
  static Future<RoomAccess> member(
    Session session,
    String roomCode,
    String token,
  ) async {
    final room = await findRoom(session, roomCode);
    final tokenHash = Tokens.hash(Validate.token(token));

    if (Tokens.constantTimeEquals(tokenHash, room.hostTokenHash)) {
      return RoomAccess._(room, ViewerRole.host, null);
    }

    final participant = await Participant.db.findFirstRow(
      session,
      where: (t) => t.tokenHash.equals(tokenHash) & t.roomId.equals(room.id!),
    );
    if (participant == null) {
      throw cpError(
        CampusPulseErrorCode.unauthorized,
        'This credential is not valid for this room.',
      );
    }
    if (participant.removedAt != null) {
      throw cpError(
        CampusPulseErrorCode.participantRemoved,
        'The host removed you from this room.',
      );
    }
    return RoomAccess._(room, ViewerRole.participant, participant);
  }

  /// Re-checks, inside a write transaction that already holds the room row
  /// lock, that [participant] has not been removed meanwhile. Removal locks
  /// the room FOR UPDATE, so a write that passed [member] just before a
  /// removal committed is refused here instead of being saved after it.
  static Future<void> stillMember(
    Session session,
    Participant participant,
    Transaction tx,
  ) async {
    final fresh = await Participant.db.findById(
      session,
      participant.id!,
      transaction: tx,
    );
    if (fresh == null || fresh.removedAt != null) {
      throw cpError(
        CampusPulseErrorCode.participantRemoved,
        'The host removed you from this room.',
      );
    }
  }

  /// Only the host of this room. A participant token gives `forbidden`.
  static Future<Room> host(
    Session session,
    String roomCode,
    String hostToken,
  ) async {
    final access = await member(session, roomCode, hostToken);
    if (access.role != ViewerRole.host) {
      throw cpError(
        CampusPulseErrorCode.forbidden,
        'Only the host can do this.',
      );
    }
    return access.room;
  }

  /// Only a participant of this room. The host token gives `forbidden`
  /// (the host does not vote).
  static Future<RoomAccess> participant(
    Session session,
    String roomCode,
    String participantToken,
  ) async {
    final access = await member(session, roomCode, participantToken);
    if (access.role != ViewerRole.participant) {
      throw cpError(
        CampusPulseErrorCode.forbidden,
        'Only participants can do this.',
      );
    }
    return access;
  }
}
