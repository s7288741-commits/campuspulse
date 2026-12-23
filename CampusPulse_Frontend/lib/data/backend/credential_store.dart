import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A room this device hosts: the host token proves it to the server.
class HostedRoomCredential {
  const HostedRoomCredential({required this.roomCode, required this.token});

  final String roomCode;
  final String token;

  Map<String, String> toJson() => {'code': roomCode, 'token': token};

  static HostedRoomCredential? fromJson(Object? json) {
    if (json is! Map) return null;
    final code = json['code'];
    final token = json['token'];
    if (code is! String || token is! String) return null;
    return HostedRoomCredential(roomCode: code, token: token);
  }
}

/// A room this device joined as a participant.
class JoinedRoomCredential {
  const JoinedRoomCredential({
    required this.roomCode,
    required this.token,
    required this.participantId,
    required this.nickname,
  });

  final String roomCode;
  final String token;
  final int participantId;
  final String nickname;

  Map<String, Object> toJson() => {
    'code': roomCode,
    'token': token,
    'participantId': participantId,
    'nickname': nickname,
  };

  static JoinedRoomCredential? fromJson(Object? json) {
    if (json is! Map) return null;
    final code = json['code'];
    final token = json['token'];
    final id = json['participantId'];
    final nickname = json['nickname'];
    if (code is! String || token is! String || id is! int) return null;
    if (nickname is! String) return null;
    return JoinedRoomCredential(
      roomCode: code,
      token: token,
      participantId: id,
      nickname: nickname,
    );
  }
}

/// Room tokens kept on this device only (shared_preferences: local storage
/// on web). The server returns each token once; it is never logged, never
/// shown on screen and never sent anywhere except back to the server.
class CredentialStore {
  /// [namespace] separates stores that share one device storage (tests
  /// simulate several devices in one process).
  CredentialStore({this.namespace = 'campuspulse'});

  final String namespace;

  String get _hostedKey => '$namespace.hostedRooms';
  String get _joinedKey => '$namespace.joinedRooms';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<List<HostedRoomCredential>> hostedRooms() async {
    final raw = (await _prefs).getString(_hostedKey);
    return [
      for (final item in _decodeList(raw)) ?HostedRoomCredential.fromJson(item),
    ];
  }

  Future<void> saveHosted(HostedRoomCredential room) async {
    final list = [
      room,
      for (final r in await hostedRooms())
        if (r.roomCode != room.roomCode) r,
    ];
    await (await _prefs).setString(
      _hostedKey,
      jsonEncode([for (final r in list) r.toJson()]),
    );
  }

  Future<void> forgetHosted(String roomCode) async {
    final list = [
      for (final r in await hostedRooms())
        if (r.roomCode != roomCode) r,
    ];
    await (await _prefs).setString(
      _hostedKey,
      jsonEncode([for (final r in list) r.toJson()]),
    );
  }

  Future<JoinedRoomCredential?> joined(String roomCode) async {
    for (final item in _decodeList((await _prefs).getString(_joinedKey))) {
      final c = JoinedRoomCredential.fromJson(item);
      if (c != null && c.roomCode == roomCode) return c;
    }
    return null;
  }

  /// The room joined last on this device, if any (newest is stored first).
  Future<JoinedRoomCredential?> lastJoined() async {
    for (final item in _decodeList((await _prefs).getString(_joinedKey))) {
      final c = JoinedRoomCredential.fromJson(item);
      if (c != null) return c;
    }
    return null;
  }

  Future<void> saveJoined(JoinedRoomCredential c) async {
    final others = [
      for (final item in _decodeList((await _prefs).getString(_joinedKey)))
        ?JoinedRoomCredential.fromJson(item),
    ].where((o) => o.roomCode != c.roomCode);
    await (await _prefs).setString(
      _joinedKey,
      jsonEncode([c.toJson(), for (final o in others) o.toJson()]),
    );
  }

  Future<void> forgetJoined(String roomCode) async {
    final keep = [
      for (final item in _decodeList((await _prefs).getString(_joinedKey)))
        ?JoinedRoomCredential.fromJson(item),
    ].where((o) => o.roomCode != roomCode);
    await (await _prefs).setString(
      _joinedKey,
      jsonEncode([for (final o in keep) o.toJson()]),
    );
  }

  static List<Object?> _decodeList(String? raw) {
    if (raw == null) return const [];
    try {
      final value = jsonDecode(raw);
      return value is List ? value : const [];
    } on FormatException {
      return const [];
    }
  }
}
