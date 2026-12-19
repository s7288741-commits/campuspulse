import 'package:material_ui/material_ui.dart';

/// CampusPulse colour tokens: warm umber surfaces, soft stone text and one blush accent.
abstract final class AppColors {
  // Surfaces, darkest to lightest.
  static const night = Color(0xFF15110F); // page background
  static const deep = Color(0xFF1B1613); // sheets, dialogs
  static const navy = Color(0xFF211C18); // cards, menus
  static const dusk = Color(0xFF2D2621); // raised / selected surfaces
  static const mauve = Color(0xFF8B827C); // secondary chart colour (slate blue)

  /// Warnings: low time, attention badges.
  static const ember = Color(0xFFE6B867);

  /// The one accent: buttons, active tabs, key numbers.
  static const accent = Color(0xFFE2B0A0);
  static const accentLight = Color(0xFFF0CFC4);

  static const text = Color(0xFFF4F2ED);
  static const textMuted = Color(0xFFB3ACA5);

  static const success = Color(0xFFA6CBA9);
  static const danger = Color(0xFFE58A7C);
  static const dangerSoft = Color(0xFFF0B3A8);
  static const info = Color(0xFFB5C3D1);

  static Color get line => Colors.white.withValues(alpha: 0.10);
}
