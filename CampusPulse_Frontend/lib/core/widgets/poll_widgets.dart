import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'buttons.dart';
import 'countdown.dart';
import 'status_pill.dart';

String optionLetter(int index) => String.fromCharCode(65 + index);

/// One answer. Tap to select; the selected card glows gold.
class PollOptionCard extends StatefulWidget {
  const PollOptionCard({
    super.key,
    required this.index,
    required this.label,
    this.selected = false,
    this.onTap,
    this.compact = false,
  });

  final int index;
  final String label;
  final bool selected;

  /// Null makes the card non-interactive (previews, closed polls).
  final VoidCallback? onTap;
  final bool compact;

  @override
  State<PollOptionCard> createState() => _PollOptionCardState();
}

class _PollOptionCardState extends State<PollOptionCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final lit = selected || (_hover && widget.onTap != null);
    final radius = BorderRadius.circular(widget.compact ? 16 : 20);
    return Semantics(
      button: widget.onTap != null,
      selected: selected,
      label: 'Option ${optionLetter(widget.index)}: ${widget.label}',
      // The child is hidden from assistive technology, so the action has to
      // be offered here: without it a screen reader could not press this.
      onTap: widget.onTap,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: radius,
          color: Colors.white.withValues(
            alpha: selected
                ? 0.12
                : lit
                ? 0.08
                : 0.045,
          ),
          border: Border.all(
            color: selected
                ? AppColors.accent
                : Colors.white.withValues(alpha: lit ? 0.3 : 0.14),
            width: selected ? 1.6 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.25),
                    blurRadius: 26,
                    spreadRadius: -6,
                  ),
                ]
              : const [],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: widget.onTap,
            onHover: (v) => setState(() => _hover = v),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.compact ? 14 : 20,
                vertical: widget.compact ? 12 : 20,
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: widget.compact ? 28 : 36,
                    height: widget.compact ? 28 : 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected
                          ? AppColors.accent
                          : Colors.white.withValues(alpha: 0.08),
                    ),
                    child: selected
                        ? const Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: AppColors.night,
                          )
                        : Text(
                            optionLetter(widget.index),
                            style: AppText.label(
                              size: widget.compact ? 12 : 14,
                              color: AppColors.textMuted,
                              spacing: 0,
                            ),
                          ),
                  ),
                  SizedBox(width: widget.compact ? 12 : 18),
                  Expanded(
                    child: Text(
                      widget.label.isEmpty ? '\u2014' : widget.label,
                      style: AppText.serif(
                        widget.compact ? 19 : 26,
                        height: 1.15,
                        color: widget.label.isEmpty
                            ? AppColors.textMuted.withValues(alpha: 0.5)
                            : AppColors.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How a participant's phone will show the poll. Used in the creator.
class PollPreview extends StatelessWidget {
  const PollPreview({
    super.key,
    required this.roomName,
    required this.question,
    required this.options,
    this.durationSeconds,
  });

  final String roomName;
  final String question;
  final List<String> options;

  /// Shown as a timer chip when the poll will be timed.
  final int? durationSeconds;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
        decoration: BoxDecoration(
          color: AppColors.deep.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(38),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.18),
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 40,
              offset: const Offset(0, 20),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 56,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const StatusPill(kind: PillKind.live, label: 'Live poll'),
                const Spacer(),
                Flexible(
                  child: Text(
                    roomName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption(),
                  ),
                ),
              ],
            ),
            if (durationSeconds != null) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(
                    Icons.timer_outlined,
                    size: 16,
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${formatClock(durationSeconds! * 1000)} to vote',
                    style: AppText.code(13, color: AppColors.accentLight),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            Text(
              question.trim().isEmpty
                  ? 'Your question appears here'
                  : question.trim(),
              style: AppText.serif(
                26,
                height: 1.12,
                color: question.trim().isEmpty
                    ? AppColors.textMuted.withValues(alpha: 0.5)
                    : AppColors.text,
              ),
            ),
            const SizedBox(height: 18),
            for (var i = 0; i < options.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PollOptionCard(
                  index: i,
                  label: options[i].trim(),
                  compact: true,
                ),
              ),
            const SizedBox(height: 6),
            const PrimaryButton(
              label: 'Submit vote',
              expand: true,
              compact: true,
              onPressed: null,
            ),
          ],
        ),
      ),
    );
  }
}

/// "7 of 13 voted" with an animated fill.
class ParticipationBar extends StatelessWidget {
  const ParticipationBar({super.key, required this.voted, required this.total});

  final int voted;
  final int total;

  @override
  Widget build(BuildContext context) {
    final value = total == 0 ? 0.0 : (voted / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('$voted', style: AppText.code(44, weight: FontWeight.w300)),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text('of $total voted', style: AppText.body()),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '${(value * 100).round()}%',
                style: AppText.code(16, color: AppColors.text),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: Stack(
            children: [
              Container(
                height: 10,
                color: Colors.white.withValues(alpha: 0.08),
              ),
              TweenAnimationBuilder<double>(
                tween: Tween(end: value),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => FractionallySizedBox(
                  widthFactor: v.clamp(0.0, 1.0),
                  child: Container(
                    height: 10,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.accentLight, AppColors.accent],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Soft expanding rings: "we're listening for the host".
class WaitingPulse extends StatefulWidget {
  const WaitingPulse({
    super.key,
    this.icon = Icons.hourglass_top_rounded,
    this.size = 140,
  });

  final IconData icon;
  final double size;

  @override
  State<WaitingPulse> createState() => _WaitingPulseState();
}

class _WaitingPulseState extends State<WaitingPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          painter: _PulsePainter(_c.value),
          child: Center(
            child: Container(
              width: widget.size * 0.4,
              height: widget.size * 0.4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accent.withValues(alpha: 0.14),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.5),
                ),
              ),
              child: Icon(
                widget.icon,
                color: AppColors.accentLight,
                size: widget.size * 0.17,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PulsePainter extends CustomPainter {
  _PulsePainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final maxR = size.width / 2;
    for (var i = 0; i < 3; i++) {
      final p = (t + i / 3) % 1;
      final r = maxR * (0.4 + 0.6 * p);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = AppColors.accent.withValues(
            alpha: 0.5 * (1 - math.pow(p, 1.4)),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_PulsePainter old) => old.t != t;
}

/// Clearly-labelled stand-in for things the host does on another screen.
/// Removed once the real backend drives the room.
class DemoControls extends StatelessWidget {
  const DemoControls({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // Host-only actions never appear in a build with demo controls off.
    if (!AppConfig.demoControls) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
        color: Colors.black.withValues(alpha: 0.18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.science_outlined,
                size: 15,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 8),
              Text(
                'DEMO CONTROLS \u00b7 ACTS AS THE HOST',
                style: AppText.label(
                  size: 10.5,
                  color: AppColors.textMuted,
                  spacing: 2.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(spacing: 10, runSpacing: 10, children: children),
        ],
      ),
    );
  }
}
