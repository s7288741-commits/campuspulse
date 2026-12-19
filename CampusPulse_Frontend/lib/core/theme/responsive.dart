import 'package:flutter/widgets.dart';

abstract final class Breakpoints {
  static const double tablet = 700;
  static const double desktop = 1024;
}

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  bool get isMobile => screenWidth < Breakpoints.tablet;
  bool get isDesktop => screenWidth >= Breakpoints.desktop;
  bool get isTablet => !isMobile && !isDesktop;

  /// Horizontal page gutter.
  double get pagePadding => isMobile
      ? 20
      : isDesktop
      ? 48
      : 32;

  T responsive<T>({required T mobile, T? tablet, required T desktop}) {
    if (isDesktop) return desktop;
    if (isMobile) return mobile;
    return tablet ?? desktop;
  }
}
