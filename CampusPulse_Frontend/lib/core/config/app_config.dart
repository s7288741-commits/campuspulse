import 'package:flutter/foundation.dart';

/// Build-time switches. No secrets live here: the frontend holds no API keys.
/// Room tokens come from the server at run time and are kept on the device.
abstract final class AppConfig {
  /// The CampusPulse server, e.g. `http://localhost:8080/`. Set it with
  /// `--dart-define=CAMPUSPULSE_SERVER=<url>`. When it is set the app runs
  /// **live** against the Serverpod backend; when it is empty the app runs
  /// on local sample data (the original frontend demo).
  static const serverUrl = String.fromEnvironment('CAMPUSPULSE_SERVER');

  /// True when the app talks to the real backend.
  static const isLive = serverUrl != '';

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
