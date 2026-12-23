import 'dart:convert';

import 'credential_store.dart';
import 'tab_storage_stub.dart'
    if (dart.library.js_interop) 'tab_storage_web.dart'
    as storage;

/// Who this browser tab is in a room, so a page reload brings back the same
/// person. Kept for this tab only (web: session storage, gone when the tab
/// closes; elsewhere: memory). Handled like every saved key: never logged,
/// never shown, sent only to the server.
class TabStore {
  static const _key = 'campuspulse.tab';

  JoinedRoomCredential? read() {
    final raw = storage.read(_key);
    if (raw == null) return null;
    try {
      return JoinedRoomCredential.fromJson(jsonDecode(raw));
    } on FormatException {
      return null;
    }
  }

  void write(JoinedRoomCredential? c) =>
      storage.write(_key, c == null ? null : jsonEncode(c.toJson()));
}

/// Keeps the value in memory (tests that simulate several tabs).
class MemoryTabStore extends TabStore {
  JoinedRoomCredential? _value;

  @override
  JoinedRoomCredential? read() => _value;

  @override
  void write(JoinedRoomCredential? c) => _value = c;
}
