import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Build-time switches. No secrets live here: the frontend holds no API keys.
/// Room tokens come from the server at run time and are kept on the device.
abstract final class AppConfig {
  /// The CampusPulse server, set with `--dart-define=CAMPUSPULSE_SERVER=…`:
  ///
  /// * a URL such as `http://localhost:8080/`: the app runs **live** against
  ///   that Serverpod server;
  /// * `auto`: the app runs live against the server that served the web
  ///   app. It asks that server for its public API address
  ///   (`assets/config.json`) before the first screen. This is the deployed
  ///   build, so the same build works on any host;
  /// * empty: the app runs on local sample data (the original demo).
  static const serverSetting = String.fromEnvironment('CAMPUSPULSE_SERVER');

  /// True when the app talks to the real backend.
  static const isLive = serverSetting != '';

  /// True when the API address comes from the hosting server at start-up.
  static const followsHost = serverSetting == 'auto';

  static String _serverUrl = followsHost ? '' : withSlash(serverSetting);

  /// The API server, always ending in `/`. With [followsHost] it is known
  /// once [resolveServerUrl] has finished (main awaits it).
  static String get serverUrl => _serverUrl;

  /// Looks up the API address when [followsHost] is set; otherwise does
  /// nothing. If the lookup fails, the app falls back to the page's own
  /// origin, so requests fail visibly instead of going to a guessed host.
  static Future<void> resolveServerUrl({AssetBundle? bundle}) async {
    if (!followsHost) return;
    String? found;
    try {
      final raw = await (bundle ?? rootBundle).loadString(
        'assets/config.json',
        cache: false,
      );
      found = apiUrlFromConfig(raw);
    } on Object {
      found = null;
    }
    _serverUrl = withSlash(found ?? Uri.base.origin);
  }

  /// Reads `apiUrl` from the server's `config.json`. Returns null unless it
  /// is an absolute http or https URL with a host.
  @visibleForTesting
  static String? apiUrlFromConfig(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final value = decoded['apiUrl'];
      if (value is! String) return null;
      final uri = Uri.tryParse(value);
      if (uri == null ||
          !(uri.scheme == 'https' || uri.scheme == 'http') ||
          uri.host.isEmpty) {
        return null;
      }
      return withSlash(uri.toString());
    } on FormatException {
      return null;
    }
  }

  /// Adds a trailing `/`, which the Serverpod client expects.
  @visibleForTesting
  static String withSlash(String url) =>
      url.isEmpty || url.endsWith('/') ? url : '$url/';

  /// Mock-stage stand-ins for the host on participant screens (launch a
  /// poll, reveal results, end the room). They exist only because the mock
  /// state lives inside one browser tab. Turn them off with
  /// `--dart-define=GATHERLY_DEMO_CONTROLS=false`; they must be deleted
  /// when the real backend is connected.
  /// Always off in live mode: there the real host drives the room.
  static const demoControls =
      !isLive &&
      bool.fromEnvironment('GATHERLY_DEMO_CONTROLS', defaultValue: true);

  /// The component gallery and role switcher are debug-build only.
  static const devTools = kDebugMode;
}
