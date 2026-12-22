import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';

/// Wordmark with a two-circle glyph: people gathering. Tapping returns home.
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.onTap});

  /// Defaults to going to the landing page.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'CampusPulse home',
      // The child is hidden from assistive technology, so the action has to
      // be offered here: without it a screen reader could not press this.
      onTap: onTap ?? () => context.go(AppRoutes.landing),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap ?? () => context.go(AppRoutes.landing),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomPaint(size: const Size(30, 20), painter: _GlyphPainter()),
              const SizedBox(width: 12),
              Text(
                'CampusPulse',
                style: AppText.brand(context.isMobile ? 21 : 24),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height / 2 - 1;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(
      Offset(r + 1, size.height / 2),
      r,
      stroke..color = AppColors.text,
    );
    canvas.drawCircle(
      Offset(size.width - r - 1, size.height / 2),
      r,
      stroke..color = AppColors.accent,
    );
  }

  @override
  bool shouldRepaint(_GlyphPainter old) => false;
}
