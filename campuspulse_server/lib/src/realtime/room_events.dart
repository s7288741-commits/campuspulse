import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Publishing side of the real-time system.
///
/// PostgreSQL is the source of truth; these messages are only a fast way to
/// tell connected devices that something changed. Two rules:
///   1. Publish only AFTER the database change has committed, so an event
///      never announces something that was rolled back.
///   2. Publishing can never fail a request whose data is already saved. If
///      it fails, the error is logged and clients recover with getRoomState.
abstract final class RoomEvents {
  /// One channel per room, named from the database room id on the server.
  /// A client can never choose or influence this name.
  static String channel(int roomId) => 'room:$roomId';

  /// Builds and posts a broadcast. Never throws.
  static Future<void> announce(
    Session session,
    int roomId,
    Future<RoomBroadcast> Function() build,
  ) async {
    try {
      final broadcast = await build();
      await session.messages.postMessage(channel(roomId), broadcast);
    } catch (e, stackTrace) {
      session.log(
        'Could not publish a real-time update for room $roomId. The data is '
        'saved; clients will catch up through getRoomState.',
        level: LogLevel.error,
        exception: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// The same event for host and participants.
  static RoomBroadcast toEveryone(RoomEvent event) =>
      RoomBroadcast(publicEvent: event, hostEvent: event);

  /// An event only the host may see.
  static RoomBroadcast toHostOnly(RoomEvent event) =>
      RoomBroadcast(hostEvent: event);

  /// The version of [broadcast] this subscriber may receive: the host
  /// version, the author version (for that one participant), or the public
  /// version. Null means "nothing for you".
  static RoomEvent? forViewer(
    RoomBroadcast broadcast,
    ViewerRole role,
    int? participantId,
  ) {
    if (role == ViewerRole.host) return broadcast.hostEvent;
    if (broadcast.authorEvent != null &&
        participantId != null &&
        participantId == broadcast.authorParticipantId) {
      return broadcast.authorEvent;
    }
    return broadcast.publicEvent;
  }
}
