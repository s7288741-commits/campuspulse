import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../state/session_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

String formatClock(int ms) {
  final total = (ms / 1000).ceil();
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = total % 60;
  final ss = s.toString().padLeft(2, '0');
  return h > 0
      ? '$h:${m.toString().padLeft(2, '0')}:$ss'
      : '${m.toString().padLeft(2, '0')}:$ss';
}

/// How the timer should look right now.
enum CountdownPhase { running, low, paused, closed }

CountdownPhase countdownPhase(Poll poll, DateTime serverNow) {
  final t = poll.timer;
  if (t == null) return CountdownPhase.closed;
  if (poll.status != PollStatus.live || t.isExpired(serverNow)) {
    return CountdownPhase.closed;
  }
  if (t.isPaused) return CountdownPhase.paused;
  final left = t.remainingMs(serverNow);
  return left <= 10000 || left / t.durationMs <= 0.2
      ? CountdownPhase.low
      : CountdownPhase.running;
}

/// The shared poll countdown. It never counts on its own: every frame it
/// reads the poll's timer and the server clock, so a refresh, a reconnect or
/// a second device all show the same time.
class PollCountdown extends ConsumerStatefulWidget {
  const PollCountdown({
    super.key,
    required this.poll,
    this.size = 140,
    this.compact = false,
  });

  final Poll poll;
  final double size;

  /// Small pill (ring and time) for headers.
  final bool compact;

  @override
  ConsumerState<PollCountdown> createState() => _PollCountdownState();
}

class _PollCountdownState extends ConsumerState<PollCountdown> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Color _color(CountdownPhase phase) => switch (phase) {
    CountdownPhase.running => AppColors.accent,
    CountdownPhase.low => AppColors.ember,
    CountdownPhase.paused => AppColors.info,
    CountdownPhase.closed => AppColors.textMuted,
  };

  @override
  Widget build(BuildContext context) {
    final timer = widget.poll.timer;
    if (timer == null) return const SizedBox.shrink();
    final now = ref.watch(serverClockProvider).now();
    final phase = countdownPhase(widget.poll, now);
    final left = phase == CountdownPhase.closed ? 0 : timer.remainingMs(now);
    final fraction = timer.durationMs == 0 ? 0.0 : left / timer.durationMs;
    final color = _color(phase);
    final pulse = phase == CountdownPhase.low
        ? 0.5 + 0.5 * math.sin(DateTime.now().millisecondsSinceEpoch / 260)
        : 0.0;
    final text = formatClock(left);
    final label = switch (phase) {
      CountdownPhase.running => 'REMAINING',
      CountdownPhase.low => 'ENDING SOON',
      CountdownPhase.paused => 'PAUSED',
      CountdownPhase.closed => 'VOTING CLOSED',
    };

    final semantics = switch (phase) {
      CountdownPhase.closed => 'Voting is closed',
      CountdownPhase.paused => 'Timer paused at $text',
      _ => '$text remaining',
    };

    if (widget.compact) {
      return Semantics(
        label: semantics,
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: color.withValues(alpha: 0.5)),
            color: color.withValues(alpha: 0.10 + 0.08 * pulse),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: CustomPaint(
                  painter: _RingPainter(fraction, color, width: 3),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                phase == CountdownPhase.closed ? 'Closed' : text,
                style: AppText.code(14, color: color, weight: FontWeight.w500),
              ),
              if (phase == CountdownPhase.paused) ...[
                const SizedBox(width: 6),
                Icon(Icons.pause_rounded, size: 14, color: color),
              ],
            ],
          ),
        ),
      );
    }

    final s = widget.size;
    return Semantics(
      label: semantics,
      child: SizedBox(
        width: s,
        height: s,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (phase == CountdownPhase.low)
              Container(
                width: s * 0.86,
                height: s * 0.86,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.10 + 0.22 * pulse),
                      blurRadius: 30,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            CustomPaint(
              size: Size.square(s),
              painter: _RingPainter(fraction, color, width: s * 0.055),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  text,
                  style: AppText.code(
                    s * 0.25,
                    weight: FontWeight.w300,
                    color: phase == CountdownPhase.closed
                        ? AppColors.textMuted
                        : AppColors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: AppText.label(
                    color: color,
                    size: s * 0.072,
                    spacing: 2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.fraction, this.color, {required this.width});

  final double fraction;
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final inset = rect.deflate(width / 2);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = Colors.white.withValues(alpha: 0.08);
    canvas.drawArc(inset, 0, math.pi * 2, false, track);
    if (fraction <= 0) return;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color;
    canvas.drawArc(
      inset,
      -math.pi / 2,
      math.pi * 2 * fraction.clamp(0.0, 1.0),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction || old.color != color || old.width != width;
}
