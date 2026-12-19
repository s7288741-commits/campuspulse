import '../../data/models.dart';

/// Join links and invitation text. The QR code encodes [joinLink]; the
/// scanner reads the room code back out with [parseCode].
abstract final class RoomLinks {
  static String joinLink(String code) => 'campuspulse://join/$code';

  static final _bare = RegExp(r'^[A-Za-z0-9]{6}$');
  static final _link = RegExp(r'^campuspulse://join/([A-Za-z0-9]{6})$');

  /// Reads a room code out of scanned or pasted text. Only two shapes are
  /// accepted: a bare six-character code, or a `campuspulse://join/CODE` link.
  /// Anything else (other schemes, hosts, extra paths, queries) is rejected,
  /// and the result is only ever used as a room-code lookup, never as a
  /// navigation target.
  static String? parseCode(String? raw) {
    if (raw == null) return null;
    final t = raw.trim();
    if (t.isEmpty || t.length > 64) return null;
    if (_bare.hasMatch(t)) return t.toUpperCase();
    final m = _link.firstMatch(t);
    return m?.group(1)?.toUpperCase();
  }

  static String inviteText(Room room) =>
      'Join "${room.name}" on CampusPulse.\n'
      'Room code: ${room.code}\n'
      '${joinLink(room.code)}';
}
