import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// True when the person has asked the system to reduce motion.
bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeOf(context)?.disableAnimations ?? false;

/// A number that counts up when it first appears and glides when it changes.
/// Understands values like "12", "92%" and "1,204".
class CountUpText extends StatelessWidget {
  const CountUpText(
    this.value, {
    super.key,
    required this.style,
    this.duration = const Duration(milliseconds: 1100),
  });

  final String value;
  final TextStyle style;
  final Duration duration;

  static final _re = RegExp(r'^(\d[\d,]*)(.*)$');

  @override
  Widget build(BuildContext context) {
    final m = _re.firstMatch(value);
    if (m == null || reduceMotion(context)) {
      return Text(value, style: style, maxLines: 1);
    }
    final target = int.tryParse(m.group(1)!.replaceAll(',', ''));
    if (target == null) return Text(value, style: style, maxLines: 1);
    final suffix = m.group(2)!;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (_, v, _) =>
          Text('${v.round()}$suffix', style: style, maxLines: 1),
    );
  }
}

/// Scales slightly while pressed, so every tap has weight.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.scale = 0.97});
  final Widget child;
  final double scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => setState(() => _down = true),
      onPointerUp: (_) => setState(() => _down = false),
      onPointerCancel: (_) => setState(() => _down = false),
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// A one-shot burst of sparks behind [child]: for the moments that matter
/// (an answer counted, a winner revealed).
class CelebrationBurst extends StatefulWidget {
  const CelebrationBurst({
    super.key,
    required this.child,
    this.radius = 150,
    this.delay = const Duration(milliseconds: 250),
  });

  final Widget child;
  final double radius;
  final Duration delay;

  @override
  State<CelebrationBurst> createState() => _BurstState();
}

class _BurstState extends State<CelebrationBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted && !reduceMotion(context)) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _BurstPainter(_c, widget.radius)),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t, this.radius) : super(repaint: t);
  final Animation<double> t;
  final double radius;

  static const _n = 28;

  @override
  void paint(Canvas canvas, Size size) {
    if (t.value == 0 || t.value == 1) return;
    final center = size.center(Offset.zero);
    final p = Curves.easeOutCubic.transform(t.value);
    final r = math.Random(9);
    final paint = Paint();
    for (var i = 0; i < _n; i++) {
      final a = (i / _n) * math.pi * 2 + r.nextDouble() * 0.4;
      final dist = radius * (0.35 + r.nextDouble() * 0.65) * p;
      final pos = center + Offset(math.cos(a), math.sin(a)) * dist;
      final fade = (1 - t.value);
      paint.color = (i.isEven ? AppColors.accentLight : AppColors.text)
          .withValues(alpha: 0.9 * fade);
      canvas.drawCircle(
        pos,
        (1.2 + r.nextDouble() * 1.8) * (1 - 0.5 * p),
        paint,
      );
    }
    // One soft ring.
    canvas.drawCircle(
      center,
      radius * 0.9 * p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = AppColors.accent.withValues(alpha: 0.35 * (1 - t.value)),
    );
  }

  @override
  bool shouldRepaint(_BurstPainter old) => false;
}
