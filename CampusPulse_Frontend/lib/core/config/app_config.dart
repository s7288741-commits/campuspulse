import 'package:flutter/foundation.dart';

/// Build-time switches. No secrets live here: the frontend holds no API keys
/// or tokens, and the backend connection will be configured separately.
abstract final class AppConfig {
  /// Mock-stage stand-ins for the host on participant screens (launch a
  /// poll, reveal results, end the room). They exist only because the mock
  /// state lives inside one browser tab. Turn them off with
  /// `--dart-define=GATHERLY_DEMO_CONTROLS=false`; they must be deleted
  /// when the real backend is connected.
  static const demoControls = bool.fromEnvironment(
    'GATHERLY_DEMO_CONTROLS',
    defaultValue: true,
  );

  /// The component gallery and role switcher are debug-build only.
  static const devTools = kDebugMode;
}
