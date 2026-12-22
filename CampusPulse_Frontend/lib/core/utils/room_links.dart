import 'package:flutter/foundation.dart' show kIsWeb;

import '../../data/models.dart';

/// Join links and invitation text. The QR code encodes [joinLink]; the
/// scanner reads the room code back out with [parseCode].
abstract final class RoomLinks {
  /// The link a QR code and the invite text carry. On the web it opens
  /// this same site at the join screen with the code filled in, so any
  /// phone camera can follow it; elsewhere the app's own link.
  static String joinLink(String code, {Uri? base}) {
    final at = base ?? (kIsWeb ? Uri.base : null);
    if (at == null || !(at.scheme == 'https' || at.scheme == 'http')) {
      return 'campuspulse://join/$code';
    }
    final site = at.replace(query: '', fragment: '').toString();
    final root = site.replaceAll(RegExp(r'[?#]+$'), '');
    return '$root#/join?code=$code';
  }

  static final _bare = RegExp(r'^[A-Za-z0-9]{6}$');
  static final _link = RegExp(r'^campuspulse://join/([A-Za-z0-9]{6})$');
  static final _web = RegExp(
    r'^https?://[^\s#?]+#/join\?code=([A-Za-z0-9]{6})$',
  );

  /// Reads a room code out of scanned or pasted text. Only three shapes are
  /// accepted: a bare six-character code, a `campuspulse://join/CODE` link,
  /// or a web join link ending in `#/join?code=CODE`. Anything else is
  /// rejected, and only the code is ever used, as a room-code lookup: the
  /// scanned link itself is never opened, so a QR pointing at another site
  /// cannot send anyone there.
  static String? parseCode(String? raw) {
    if (raw == null) return null;
    final t = raw.trim();
    if (t.isEmpty || t.length > 300) return null;
    if (_bare.hasMatch(t)) return t.toUpperCase();
    final m = _link.firstMatch(t) ?? _web.firstMatch(t);
    return m?.group(1)?.toUpperCase();
  }

  static String inviteText(Room room) =>
      'Join "${room.name}" on CampusPulse.\n'
      'Room code: ${room.code}\n'
      '${joinLink(room.code)}';
}
