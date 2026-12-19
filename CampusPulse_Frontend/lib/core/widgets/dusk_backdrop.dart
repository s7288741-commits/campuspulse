import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'constellation.dart';

/// The page background: deep slate-navy with two soft blue-teal glows.
/// A faint drifting constellation sits on top: the product's signature.
class DuskBackdrop extends StatelessWidget {
  const DuskBackdrop({super.key, this.horizon = 0.5});

  /// Kept for compatibility with older callers. Not used.
  final double horizon;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ColoredBox(
        color: AppColors.night,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // One warm, barely-there light from the top right.
            _Glow(
              alignment: const Alignment(0.95, -1.1),
              color: AppColors.accent.withValues(alpha: 0.07),
              radius: 1.1,
            ),
            const AmbientConstellation(),
          ],
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({
    required this.alignment,
    required this.color,
    required this.radius,
  });
  final Alignment alignment;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: alignment,
          radius: radius,
          colors: [color, Colors.transparent],
        ),
      ),
    );
  }
}
