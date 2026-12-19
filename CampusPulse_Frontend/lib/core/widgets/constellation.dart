import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// CampusPulse's signature: a room is a constellation. Every person who joins is a
/// star, and each star lights up when that person answers.
///
/// [AmbientConstellation] is the quiet, drifting version used behind pages.
/// [RoomConstellation] is the live one: it shows real counts.

// ---------------------------------------------------------------------------
// Ambient background
// ---------------------------------------------------------------------------

class AmbientConstellation extends StatefulWidget {
  const AmbientConstellation({super.key});

  @override
  State<AmbientConstellation> createState() => _AmbientState();
}

class _AmbientState extends State<AmbientConstellation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 90),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce) _c.stop();
    return IgnorePointer(
      child: CustomPaint(painter: _AmbientPainter(_c), size: Size.infinite),
    );
  }
}

class _AmbientNode {
  const _AmbientNode(this.x, this.y, this.fx, this.fy, this.phase, this.size);
  final double x, y; // 0..1 base position
  final int fx, fy; // integer drift frequencies, so the loop is seamless
  final double phase, size;
}

class _AmbientPainter extends CustomPainter {
  _AmbientPainter(this.progress) : super(repaint: progress);
  final Animation<double> progress;

  static final List<_AmbientNode> _nodes = () {
    final r = math.Random(5);
    return List.generate(
      46,
      (_) => _AmbientNode(
        r.nextDouble(),
        r.nextDouble(),
        1 + r.nextInt(3),
        1 + r.nextInt(3),
        r.nextDouble() * math.pi * 2,
        0.8 + r.nextDouble() * 1.4,
      ),
    );
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final t = progress.value * math.pi * 2;
    final count = w < 600 ? 26 : _nodes.length;
    final linkDist = math.min(190.0, math.max(110.0, w * 0.16));
    final pts = <Offset>[];
    for (var i = 0; i < count; i++) {
      final n = _nodes[i];
      pts.add(
        Offset(
          n.x * w + math.sin(t * n.fx + n.phase) * 18,
          n.y * h + math.cos(t * n.fy + n.phase) * 18,
        ),
      );
    }
    final line = Paint()
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < count; i++) {
      for (var j = i + 1; j < count; j++) {
        final d = (pts[i] - pts[j]).distance;
        if (d < linkDist) {
          line.color = AppColors.accentLight.withValues(
            alpha: 0.13 * (1 - d / linkDist),
          );
          canvas.drawLine(pts[i], pts[j], line);
        }
      }
    }
    final dot = Paint();
    for (var i = 0; i < count; i++) {
      final n = _nodes[i];
      final twinkle = 0.5 + 0.5 * math.sin(t * 6 + n.phase);
      dot.color = AppColors.accentLight.withValues(
        alpha: 0.18 + 0.32 * twinkle,
      );
      canvas.drawCircle(pts[i], n.size, dot);
    }
  }

  @override
  bool shouldRepaint(_AmbientPainter old) => false;
}

// ---------------------------------------------------------------------------
// Live room visual
// ---------------------------------------------------------------------------

/// One star per person. [lit] of the [total] have answered. [youIndex]
/// highlights the viewer's own star. Counts only: no names, no identities.
class RoomConstellation extends StatefulWidget {
  const RoomConstellation({
    super.key,
    required this.total,
    this.lit = 0,
    this.youIndex,
    this.height = 220,
    this.maxStars = 64,
  });

  final int total;
  final int lit;
  final int? youIndex;
  final double height;
  final int maxStars;

  @override
  State<RoomConstellation> createState() => _RoomConstellationState();
}

class _RoomConstellationState extends State<RoomConstellation>
    with TickerProviderStateMixin {
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();
  late final AnimationController _change = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  int _prevTotal = 0;
  int _prevLit = 0;

  @override
  void initState() {
    super.initState();
    _prevTotal = widget.total;
    _prevLit = widget.lit;
    _change.value = 1;
  }

  @override
  void didUpdateWidget(RoomConstellation old) {
    super.didUpdateWidget(old);
    if (old.total != widget.total || old.lit != widget.lit) {
      _prevTotal = old.total;
      _prevLit = old.lit;
      _change.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    _change.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Semantics(
      label: '${widget.total} in the room, ${widget.lit} answered',
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _RoomPainter(
              idle: _idle,
              change: reduce ? const AlwaysStoppedAnimation(1) : _change,
              total: math.min(widget.total, widget.maxStars),
              prevTotal: math.min(_prevTotal, widget.maxStars),
              lit: math.min(widget.lit, widget.maxStars),
              prevLit: math.min(_prevLit, widget.maxStars),
              youIndex: widget.youIndex,
            ),
          ),
        ),
      ),
    );
  }
}

class _RoomPainter extends CustomPainter {
  _RoomPainter({
    required this.idle,
    required this.change,
    required this.total,
    required this.prevTotal,
    required this.lit,
    required this.prevLit,
    required this.youIndex,
  }) : super(repaint: Listenable.merge([idle, change]));

  final Animation<double> idle;
  final Animation<double> change;
  final int total, prevTotal, lit, prevLit;
  final int? youIndex;

  /// A stable spiral layout: star i is always in the same place, so nothing
  /// jumps when people join.
  static double _scale(int n) => 0.98 / math.sqrt(math.max(n, 10) + 1.0);

  static Offset _slot(int i, Size s, double k) {
    const golden = 2.399963;
    final r = math.sqrt(i + 1.0) * k; // 0..~1 of the half size
    final a = i * golden;
    final cx = s.width / 2, cy = s.height / 2;
    return Offset(
      cx + math.cos(a) * r * s.width * 0.46,
      cy + math.sin(a) * r * s.height * 0.46,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final c = Curves.easeOutCubic.transform(change.value);
    final t = idle.value * math.pi * 2;

    // Host star at the centre.
    final hostGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.accent.withValues(alpha: 0.35),
          AppColors.accent.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 46));
    canvas.drawCircle(center, 46, hostGlow);
    canvas.drawCircle(center, 5, Paint()..color = AppColors.accentLight);
    canvas.drawCircle(
      center,
      5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = AppColors.text.withValues(alpha: 0.6),
    );

    // The whole cluster breathes as people join, so it always fills its space.
    final k = _scale(prevTotal) + (_scale(total) - _scale(prevTotal)) * c;
    final pos = [for (var i = 0; i < total; i++) _slot(i, size, k)];

    double appear(int i) {
      if (i < prevTotal) return 1;
      return c;
    }

    bool isLit(int i) => i < lit;
    double litAmount(int i) {
      if (i >= lit) return 0;
      if (i < prevLit) return 1;
      return c;
    }

    // Links: each star to the host and to its nearest earlier neighbour.
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < total; i++) {
      final a = appear(i);
      if (a <= 0) continue;
      final l = litAmount(i);
      line.color = Color.lerp(
        AppColors.textMuted.withValues(alpha: 0.12 * a),
        AppColors.accent.withValues(alpha: 0.5 * a),
        l,
      )!;
      final from = Offset.lerp(center, pos[i], a)!;
      canvas.drawLine(center, from, line);
      if (i > 0) {
        var best = 0;
        var bd = double.infinity;
        for (var j = 0; j < i; j++) {
          final d = (pos[i] - pos[j]).distanceSquared;
          if (d < bd) {
            bd = d;
            best = j;
          }
        }
        line.color = Color.lerp(
          AppColors.textMuted.withValues(alpha: 0.10 * a),
          AppColors.accent.withValues(alpha: 0.35 * a),
          isLit(i) && isLit(best) ? l : 0,
        )!;
        canvas.drawLine(pos[best], pos[i], line);
      }
    }

    // Stars.
    for (var i = 0; i < total; i++) {
      final a = appear(i);
      if (a <= 0) continue;
      final l = litAmount(i);
      final isYou = i == youIndex;
      final twinkle = 0.5 + 0.5 * math.sin(t * 2 + i * 1.7);
      final p = pos[i];
      final base = 2.6 + (isYou ? 1.4 : 0);
      final radius = base * a;
      if (l > 0) {
        // Soft halo, plus a one-off ring when the star has just lit.
        canvas.drawCircle(
          p,
          radius * (4 + 1.2 * twinkle),
          Paint()..color = AppColors.accent.withValues(alpha: 0.10 * l),
        );
        final justLit = i >= prevLit && i < lit;
        if (justLit && change.value < 1) {
          canvas.drawCircle(
            p,
            6 + 26 * c,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4
              ..color = AppColors.accentLight.withValues(alpha: 0.7 * (1 - c)),
          );
        }
      }
      if (a < 1) {
        // A ripple as a new person arrives.
        canvas.drawCircle(
          p,
          4 + 20 * c,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = AppColors.text.withValues(alpha: 0.35 * (1 - c)),
        );
      }
      canvas.drawCircle(
        p,
        radius,
        Paint()
          ..color = Color.lerp(
            AppColors.textMuted.withValues(alpha: 0.55 + 0.25 * twinkle),
            AppColors.accentLight,
            l,
          )!,
      );
      if (isYou) {
        canvas.drawCircle(
          p,
          radius + 5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = AppColors.text.withValues(alpha: 0.8),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RoomPainter old) =>
      old.total != total ||
      old.lit != lit ||
      old.prevTotal != prevTotal ||
      old.prevLit != prevLit ||
      old.youIndex != youIndex;
}

// ---------------------------------------------------------------------------
// Decorative demo for the landing page
// ---------------------------------------------------------------------------

/// A looping, purely decorative room: people join, then answer. It shows no
/// real data and says so in its semantics.
class DemoConstellation extends StatefulWidget {
  const DemoConstellation({super.key, this.height = 420});
  final double height;

  @override
  State<DemoConstellation> createState() => _DemoState();
}

class _DemoState extends State<DemoConstellation> {
  Timer? _timer;
  int _total = 4;
  int _lit = 0;
  bool _answering = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 650), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    setState(() {
      if (!_answering) {
        _total++;
        if (_total >= 26) _answering = true;
      } else {
        _lit++;
        if (_lit >= 22) {
          _answering = false;
          _total = 4;
          _lit = 0;
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RoomConstellation(total: _total, lit: _lit, height: widget.height),
    );
  }
}

/// A small caption pair under a constellation: "12 in the room · 9 answered".
class ConstellationCaption extends StatelessWidget {
  const ConstellationCaption({super.key, required this.total, this.lit});
  final int total;
  final int? lit;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _dot(AppColors.textMuted),
        const SizedBox(width: 8),
        Text('$total in the room', style: AppText.caption()),
        if (lit != null) ...[
          const SizedBox(width: 18),
          _dot(AppColors.accentLight),
          const SizedBox(width: 8),
          Text('$lit answered', style: AppText.caption()),
        ],
      ],
    );
  }

  Widget _dot(Color c) => Container(
    width: 8,
    height: 8,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
  );
}
