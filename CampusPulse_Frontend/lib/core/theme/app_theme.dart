import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'responsive.dart';

/// Typography: Bricolage Grotesque for headlines (the voice), Inter for
/// everything you read or tap (the utility).
abstract final class AppText {
  /// Headings at an exact size (no scaling). Large type is tightened.
  static TextStyle _heading(
    double size, {
    FontWeight weight = FontWeight.w400,
    double height = 1.1,
    Color color = AppColors.text,
    double letterSpacing = 0,
    FontStyle style = FontStyle.normal,
  }) => GoogleFonts.instrumentSerif(
    fontSize: size,
    fontWeight: FontWeight.w400, // the face has one weight; never fake bold
    fontStyle: style,
    height: height,
    color: color,
    letterSpacing: letterSpacing != 0
        ? letterSpacing
        : (size >= 28 ? -size * 0.018 : 0),
  );

  /// The landing headline.
  static TextStyle hero(BuildContext c, {FontStyle style = FontStyle.normal}) =>
      _heading(
        c.responsive(mobile: 58.0, tablet: 92.0, desktop: 124.0),
        height: 0.95,
        style: style,
      );

  /// Italic accent for a word or line inside a headline.
  static TextStyle italic(TextStyle base) =>
      base.copyWith(fontStyle: FontStyle.italic, color: AppColors.accent);

  /// Display type for in-card headings. These call sites were sized for a
  /// narrower serif, so sizes are scaled to sit right in Inter.
  static TextStyle serif(
    double size, {
    FontWeight weight = FontWeight.w600,
    double height = 1.2,
    Color color = AppColors.text,
    double letterSpacing = 0,
  }) => _heading(
    size >= 18 ? size * 1.0 : size,
    weight: weight,
    height: height,
    color: color,
    letterSpacing: letterSpacing,
  );

  /// The wordmark.
  static TextStyle brand(double size) => GoogleFonts.instrumentSerif(
    fontSize: size * 1.12,
    height: 1,
    color: AppColors.text,
    letterSpacing: -0.2,
  );

  static TextStyle sans(
    double size, {
    FontWeight weight = FontWeight.w400,
    double height = 1.5,
    Color color = AppColors.textMuted,
    double letterSpacing = 0,
  }) => GoogleFonts.inter(
    fontSize: size,
    fontWeight: weight,
    height: height,
    color: color,
    letterSpacing: letterSpacing,
  );

  /// Room codes and figures: level, tabular digits.
  static TextStyle code(
    double size, {
    Color color = AppColors.accentLight,
    double spacing = 0,
    FontWeight weight = FontWeight.w600,
  }) => GoogleFonts.inter(
    fontSize: size,
    fontWeight: weight,
    height: 1.1,
    color: color,
    letterSpacing: spacing,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle display(BuildContext c) => _heading(
    c.responsive(mobile: 48.0, tablet: 68.0, desktop: 88.0),
    height: 1.05,
  );

  static TextStyle headline(BuildContext c) => _heading(
    c.responsive(mobile: 38.0, tablet: 48.0, desktop: 60.0),
    height: 1.02,
  );

  /// Compact headline for narrow, phone-first columns.
  static TextStyle headlineSm(BuildContext c) => _heading(
    c.responsive(mobile: 34.0, tablet: 38.0, desktop: 40.0),
    height: 1.05,
  );

  static TextStyle title(BuildContext c) => _heading(
    c.responsive(mobile: 26.0, tablet: 28.0, desktop: 30.0),
    height: 1.15,
  );

  static TextStyle lead(BuildContext c) => sans(
    c.responsive(mobile: 16.0, tablet: 17.0, desktop: 18.0),
    height: 1.6,
    color: AppColors.textMuted,
  );

  static TextStyle body({Color color = AppColors.textMuted}) =>
      sans(15, height: 1.6, color: color);

  static TextStyle caption({Color color = AppColors.textMuted}) =>
      sans(12.5, color: color);

  /// Small uppercase eyebrow / label. Callers apply `.toUpperCase()`.
  /// Tracking is capped so labels stay compact and readable.
  static TextStyle label({
    double size = 12,
    Color color = AppColors.text,
    double spacing = 1.2,
  }) => sans(
    size,
    weight: FontWeight.w600,
    height: 1.3,
    letterSpacing: spacing.clamp(0.4, 1.4),
    color: color,
  );
}

ThemeData buildAppTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.accent,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppColors.accent,
        onPrimary: AppColors.night,
        secondary: AppColors.accentLight,
        surface: AppColors.deep,
        onSurface: AppColors.text,
        error: AppColors.danger,
      );
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
  );
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.night,
    textTheme: GoogleFonts.interTextTheme(base.textTheme)
        .apply(bodyColor: AppColors.text, displayColor: AppColors.text),
    dividerColor: AppColors.line,
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.navy,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.line),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.navy,
      behavior: SnackBarBehavior.floating,
      contentTextStyle: AppText.sans(14, color: AppColors.text),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.accent,
      selectionColor: AppColors.accent.withValues(alpha: 0.3),
    ),
  );
}
