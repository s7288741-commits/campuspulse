import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

enum PillKind { live, waiting, draft, done, ended }

/// Small status chip. "Live" gets a softly pulsing dot.
class StatusPill extends StatefulWidget {
  const StatusPill({super.key, required this.kind, this.label});

  factory StatusPill.room(RoomStatus status, {Key? key}) => StatusPill(
    key: key,
    kind: switch (status) {
      RoomStatus.waiting => PillKind.waiting,
      RoomStatus.live => PillKind.live,
      RoomStatus.ended => PillKind.ended,
    },
    label: switch (status) {
      RoomStatus.waiting => 'Waiting',
      RoomStatus.live => 'Live',
      RoomStatus.ended => 'Ended',
    },
  );

  factory StatusPill.poll(PollStatus status, {Key? key}) => StatusPill(
    key: key,
    kind: switch (status) {
      PollStatus.draft => PillKind.draft,
      PollStatus.live => PillKind.live,
      PollStatus.revealed => PillKind.done,
      PollStatus.closed => PillKind.ended,
    },
    label: switch (status) {
      PollStatus.draft => 'Draft',
      PollStatus.live => 'Live',
      PollStatus.revealed => 'Revealed',
      PollStatus.closed => 'Closed',
    },
  );

  final PillKind kind;
  final String? label;

  @override
  State<StatusPill> createState() => _StatusPillState();
}

class _StatusPillState extends State<StatusPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void initState() {
    super.initState();
    if (widget.kind == PillKind.live) _pulse.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(StatusPill old) {
    super.didUpdateWidget(old);
    if (widget.kind == PillKind.live && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (widget.kind != PillKind.live) {
      _pulse.stop();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Color get _color => switch (widget.kind) {
    PillKind.live => AppColors.success,
    PillKind.waiting => AppColors.accent,
    PillKind.draft => AppColors.textMuted,
    PillKind.done => AppColors.info,
    PillKind.ended => AppColors.textMuted,
  };

  String get _text => widget.label ?? widget.kind.name;

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (_, _) => Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                boxShadow: widget.kind == PillKind.live
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.55 * _pulse.value),
                          blurRadius: 4 + 8 * _pulse.value,
                          spreadRadius: 1 * _pulse.value,
                        ),
                      ]
                    : null,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _text.toUpperCase(),
            style: AppText.label(size: 11, color: color, spacing: 2),
          ),
        ],
      ),
    );
  }
}
