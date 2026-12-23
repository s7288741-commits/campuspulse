import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_format.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../state/session_providers.dart';
import 'host_room_scope.dart';
import '../../core/utils/plural.dart';

class PollHistoryScreen extends ConsumerWidget {
  const PollHistoryScreen({super.key, required this.roomId});
  final String roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return HostRoomScope(
      roomId: roomId,
      builder: (context, room) {
        final polls = ref
            .watch(pollsProvider)
            .where((p) => p.roomId == room.id)
            .toList();
        final ended = room.status == RoomStatus.ended;

        return PageFrame(
          section: AppSection.host,
          roomId: room.id,
          showBack: true,
          onBack: () => context.go(AppRoutes.hostRoom(room.id)),
          maxWidth: 900,
          child: Padding(
            padding: const EdgeInsets.only(top: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HISTORY',
                  style: AppText.label(color: AppColors.accent, spacing: 4),
                ),
                const SizedBox(height: 16),
                Text('Poll history', style: AppText.headline(context)),
                const SizedBox(height: 10),
                Text(room.name, style: AppText.lead(context)),
                const SizedBox(height: 28),
                Wrap(
                  spacing: 14,
                  runSpacing: 12,
                  children: [
                    PrimaryButton(
                      label: 'New poll',
                      icon: Icons.add_rounded,
                      onPressed: ended
                          ? null
                          : () => context.go(AppRoutes.hostPollCreate(room.id)),
                    ),
                    SecondaryButton(
                      label: 'Back to room',
                      onPressed: () => context.go(AppRoutes.hostRoom(room.id)),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                HostRoomTabs(roomId: room.id, current: 'history'),
                const SizedBox(height: 28),
                if (polls.isEmpty)
                  GlassCard(
                    child: FeedbackPanel(
                      FeedbackCase.noPolls,
                      actions: [
                        if (!ended)
                          PrimaryButton(
                            label: 'Create a poll',
                            onPressed: () =>
                                context.go(AppRoutes.hostPollCreate(room.id)),
                          ),
                      ],
                    ),
                  )
                else
                  for (final p in polls)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: _PollSummary(poll: p, roomId: room.id),
                    ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PollSummary extends StatelessWidget {
  const _PollSummary({required this.poll, required this.roomId});
  final Poll poll;
  final String roomId;

  @override
  Widget build(BuildContext context) {
    final live = poll.status == PollStatus.live;
    final topAnswer = poll.topAnswer;
    return GlassCard(
      highlight: live,
      padding: const EdgeInsets.all(26),
      onTap: () => context.go(
        live
            ? AppRoutes.hostPoll(roomId, poll.id)
            : AppRoutes.hostPollResults(roomId, poll.id),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusPill.poll(poll.status),
              const Spacer(),
              Text(timeAgo(poll.createdAt), style: AppText.caption()),
            ],
          ),
          const SizedBox(height: 16),
          Text(poll.question, style: AppText.serif(28, height: 1.15)),
          const SizedBox(height: 18),
          for (final o in poll.options)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _MiniBar(
                label: o.label,
                share: poll.share(o),
                leading: poll.leaders.contains(o),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                plural(poll.totalVotes, 'vote'),
                style: AppText.sans(
                  13.5,
                  color: AppColors.text,
                  weight: FontWeight.w500,
                ),
              ),
              if (topAnswer != null && !live)
                Flexible(
                  child: Text(
                    '  \u00b7  Top answer: $topAnswer',
                    style: AppText.caption(),
                  ),
                ),
              const Spacer(),
              Text(
                live ? 'Manage' : 'Results',
                style: AppText.label(
                  size: 12,
                  color: AppColors.accentLight,
                  spacing: 2.4,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.accentLight,
                size: 20,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniBar extends StatelessWidget {
  const _MiniBar({
    required this.label,
    required this.share,
    required this.leading,
  });
  final String label;
  final double share;
  final bool leading;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.sans(
              13.5,
              color: leading ? AppColors.text : AppColors.textMuted,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: Stack(
              children: [
                Container(
                  height: 6,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                FractionallySizedBox(
                  widthFactor: share.clamp(0.0, 1.0),
                  child: Container(
                    height: 6,
                    color: leading
                        ? AppColors.accent
                        : AppColors.textMuted.withValues(alpha: 0.45),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          width: 48,
          child: Text(
            '${(share * 100).round()}%',
            textAlign: TextAlign.right,
            style: AppText.sans(13, color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }
}
