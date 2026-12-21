import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/engagement.dart';
import '../../state/insight_providers.dart';
import '../../state/qa_providers.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'glass_card.dart';
import 'room_widgets.dart';
import '../utils/plural.dart';

Color rankColor(int rank) => switch (rank) {
  1 => AppColors.accent,
  2 => const Color(0xFFBDB7B0),
  3 => AppColors.ember,
  _ => AppColors.textMuted,
};

/// Up / down / steady marker for rank movement.
class MovementBadge extends StatelessWidget {
  const MovementBadge(this.movement, {super.key});
  final int movement;

  @override
  Widget build(BuildContext context) {
    if (movement == 0) {
      return const SizedBox(
        width: 34,
        child: Icon(Icons.remove_rounded, size: 14, color: AppColors.textMuted),
      );
    }
    final up = movement > 0;
    final color = up ? AppColors.success : AppColors.dangerSoft;
    return Semantics(
      label: up
          ? 'Up ${movement.abs()} places'
          : 'Down ${movement.abs()} places',
      child: SizedBox(
        width: 34,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              up ? Icons.arrow_drop_up_rounded : Icons.arrow_drop_down_rounded,
              color: color,
              size: 22,
            ),
            Text(
              '${movement.abs()}',
              style: AppText.code(12, color: color, weight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// The three leaders on pedestals of different heights.
class Podium extends StatelessWidget {
  const Podium({super.key, required this.entries, this.youId});

  /// Already ordered; the first three are shown.
  final List<LeaderboardEntry> entries;
  final String? youId;

  @override
  Widget build(BuildContext context) {
    final top = entries.take(3).toList();
    if (top.isEmpty) return const SizedBox.shrink();
    // Visual order: second, first, third.
    final slots = <LeaderboardEntry?>[
      top.length > 1 ? top[1] : null,
      top[0],
      top.length > 2 ? top[2] : null,
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < 3; i++)
          Expanded(
            child: slots[i] == null
                ? const SizedBox.shrink()
                : _Pedestal(
                    entry: slots[i]!,
                    height: const [96.0, 128.0, 76.0][i],
                    delay: Duration(milliseconds: const [180, 0, 320][i]),
                    isYou: slots[i]!.participantId == youId,
                  ),
          ),
      ],
    );
  }
}

class _Pedestal extends StatelessWidget {
  const _Pedestal({
    required this.entry,
    required this.height,
    required this.delay,
    required this.isYou,
  });

  final LeaderboardEntry entry;
  final double height;
  final Duration delay;
  final bool isYou;

  @override
  Widget build(BuildContext context) {
    final color = rankColor(entry.rank);
    final first = entry.rank == 1;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900) + delay,
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        final v =
            ((t * (900 + delay.inMilliseconds) - delay.inMilliseconds) / 900)
                .clamp(0.0, 1.0);
        return Opacity(
          opacity: v,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: first ? 2.4 : 1.6),
                  boxShadow: first
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.35),
                            blurRadius: 24,
                          ),
                        ]
                      : null,
                ),
                child: AvatarBadge(name: entry.nickname, size: first ? 58 : 46),
              ),
              const SizedBox(height: 10),
              Text(
                entry.nickname,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.sans(
                  14,
                  color: AppColors.text,
                  weight: FontWeight.w600,
                ),
              ),
              if (isYou)
                Text(
                  'YOU',
                  style: AppText.label(color: color, size: 9.5, spacing: 2),
                ),
              const SizedBox(height: 6),
              Text(
                '${entry.points}',
                style: AppText.code(
                  first ? 26 : 20,
                  color: color,
                  weight: FontWeight.w400,
                ),
              ),
              Text(
                'POINTS',
                style: AppText.label(
                  color: AppColors.textMuted,
                  size: 9,
                  spacing: 1.8,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                height: height * v,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.topCenter,
                padding: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  border: Border.all(color: color.withValues(alpha: 0.4)),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      color.withValues(alpha: 0.20),
                      color.withValues(alpha: 0.02),
                    ],
                  ),
                ),
                child: v < 0.5
                    ? null
                    : Text(
                        '${entry.rank}',
                        style: AppText.code(
                          first ? 34 : 26,
                          color: color,
                          weight: FontWeight.w300,
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// One ranked participant.
class LeaderboardRow extends StatelessWidget {
  const LeaderboardRow({
    super.key,
    required this.entry,
    this.isYou = false,
    this.onTap,
    this.showMovement = true,
  });

  final LeaderboardEntry entry;
  final bool isYou;
  final VoidCallback? onTap;
  final bool showMovement;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    return Semantics(
      button: onTap != null,
      label:
          'Rank ${e.rank}, ${e.nickname}${isYou ? ', you' : ''}, ${e.points} points',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isYou
                    ? AppColors.accent.withValues(alpha: 0.7)
                    : AppColors.line,
              ),
              color: isYou
                  ? AppColors.accent.withValues(alpha: 0.09)
                  : Colors.white.withValues(alpha: 0.03),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 34,
                  child: Text(
                    '${e.rank}',
                    style: AppText.code(
                      17,
                      color: rankColor(e.rank),
                      weight: FontWeight.w500,
                    ),
                  ),
                ),
                AvatarBadge(name: e.nickname, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              e.nickname,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.sans(
                                15,
                                color: AppColors.text,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (isYou) ...[
                            const SizedBox(width: 8),
                            Text(
                              'YOU',
                              style: AppText.label(
                                color: AppColors.accent,
                                size: 10,
                                spacing: 1.8,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 12,
                        children: [
                          Text(
                            '${e.pollsAnswered}/${plural(e.pollsEligible, 'poll')}',
                            style: AppText.caption(),
                          ),
                          if (e.streak >= 2)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.local_fire_department_rounded,
                                  size: 14,
                                  color: AppColors.ember,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '${e.streak} in a row',
                                  style: AppText.caption(
                                    color: AppColors.ember,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (showMovement) MovementBadge(e.movement),
                const SizedBox(width: 6),
                Text(
                  '${e.points}',
                  style: AppText.code(
                    18,
                    color: AppColors.text,
                    weight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Overall session vs a single poll.
class ScopeToggle extends StatelessWidget {
  const ScopeToggle({
    super.key,
    required this.perPoll,
    required this.onChanged,
    this.pollEnabled = true,
  });

  final bool perPoll;
  final ValueChanged<bool> onChanged;
  final bool pollEnabled;

  @override
  Widget build(BuildContext context) {
    Widget seg(String label, bool value, bool enabled) {
      final on = perPoll == value;
      return InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: enabled ? () => onChanged(value) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            color: on ? AppColors.accent.withValues(alpha: 0.18) : null,
          ),
          child: Text(
            label,
            style: AppText.sans(
              13.5,
              color: !enabled
                  ? AppColors.textMuted.withValues(alpha: 0.4)
                  : on
                  ? AppColors.accentLight
                  : AppColors.textMuted,
              weight: on ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          seg('Overall session', false, true),
          seg('Current poll', true, pollEnabled),
        ],
      ),
    );
  }
}

/// How points are earned, from [EngagementRules].
class PointsGuide extends StatelessWidget {
  const PointsGuide({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 16),
          iconColor: AppColors.textMuted,
          collapsedIconColor: AppColors.textMuted,
          title: Text(
            'How points work',
            style: AppText.sans(
              14.5,
              color: AppColors.text,
              weight: FontWeight.w600,
            ),
          ),
          children: [
            for (final line in EngagementRules.summary)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 6, right: 12),
                      child: Icon(
                        Icons.circle,
                        size: 5,
                        color: AppColors.accent,
                      ),
                    ),
                    Expanded(child: Text(line, style: AppText.body())),
                  ],
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'One answer per poll counts. Repeats earn nothing.',
                style: AppText.caption(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "#4 · 27 pts": the viewer's own standing, tappable through to the full
/// leaderboard. Hidden when the host turned the leaderboard off or there is
/// nothing to show yet.
class MyStandingChip extends ConsumerWidget {
  const MyStandingChip({
    super.key,
    required this.roomId,
    required this.participantId,
  });

  final String roomId;
  final String participantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(leaderboardOffProvider).contains(roomId)) {
      return const SizedBox.shrink();
    }
    final board = ref.watch(
      leaderboardProvider((roomId: roomId, pollId: null)),
    );
    final mine = board
        .where((e) => e.participantId == participantId)
        .firstOrNull;
    if (mine == null || board.every((e) => e.points == 0)) {
      return const SizedBox.shrink();
    }
    return Semantics(
      button: true,
      label: 'Rank ${mine.rank}, ${mine.points} points. Open leaderboard.',
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: () => context.go(AppRoutes.participantLeaderboard(roomId)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            color: AppColors.accent.withValues(alpha: 0.12),
            border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.emoji_events_outlined,
                size: 16,
                color: rankColor(mine.rank),
              ),
              const SizedBox(width: 8),
              Text(
                'Rank ${mine.rank}',
                style: AppText.sans(
                  13,
                  color: AppColors.text,
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Text('\u00b7', style: AppText.caption()),
              const SizedBox(width: 8),
              Text(
                '${mine.points} pts',
                style: AppText.code(13, color: AppColors.accentLight),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
