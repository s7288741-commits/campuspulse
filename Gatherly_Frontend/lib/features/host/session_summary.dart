import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../state/insight_providers.dart';
import '../../state/qa_providers.dart';
import 'export_sheet.dart';

/// Shown on the dashboard once a room has ended: the final picture, the top
/// of the leaderboard, and the way to the full analytics and exports.
class SessionSummaryCard extends ConsumerWidget {
  const SessionSummaryCard({super.key, required this.room});
  final Room room;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(sessionAnalyticsProvider(room.id));
    final board = ref.watch(
      leaderboardProvider((roomId: room.id, pollId: null)),
    );
    final off = ref.watch(leaderboardOffProvider).contains(room.id);
    final top = board.where((e) => e.points > 0).take(3).toList();

    return GlassCard(
      highlight: true,
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const StatusPill(kind: PillKind.ended, label: 'Session complete'),
            ],
          ),
          const SizedBox(height: 16),
          Text('That\u2019s a wrap.', style: AppText.title(context)),
          const SizedBox(height: 6),
          Text(
            '${room.name} has ended. Polls and results are read-only now.',
            style: AppText.body(),
          ),
          const SizedBox(height: 22),
          if (a.isEmpty)
            const InlineBanner(
              message: 'No polls were run in this session, so there is nothing to analyse.',
              icon: Icons.inbox_outlined,
            )
          else
            ResponsiveGrid(
              mobile: 2,
              tablet: 4,
              desktop: 4,
              gap: 12,
              children: [
                MetricCard(value: '${a.totalParticipants}', label: 'People'),
                MetricCard(value: '${a.totalPolls}', label: 'Polls'),
                MetricCard(value: '${a.totalVotes}', label: 'Votes'),
                MetricCard(
                  value: percentLabel(a.avgResponseRate),
                  label: 'Avg response',
                ),
              ],
            ),
          if (!off && top.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              'TOP OF THE LEADERBOARD',
              style: AppText.label(color: AppColors.textMuted, size: 11),
            ),
            const SizedBox(height: 10),
            for (final e in top)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 28,
                      child: Text(
                        '${e.rank}',
                        style: AppText.code(16, color: rankColor(e.rank)),
                      ),
                    ),
                    AvatarBadge(name: e.nickname, size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        e.nickname,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.sans(
                          15,
                          color: AppColors.text,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      '${e.points} pts',
                      style: AppText.code(14, color: AppColors.text),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              PrimaryButton(
                label: 'View analytics',
                icon: Icons.insights_outlined,
                onPressed: () => context.go(AppRoutes.hostAnalytics(room.id)),
              ),
              SecondaryButton(
                label: 'Export data',
                icon: Icons.download_rounded,
                onPressed: () => showExportSheet(context, room),
              ),
              SecondaryButton(
                label: 'Poll history',
                icon: Icons.history_rounded,
                onPressed: () => context.go(AppRoutes.hostHistory(room.id)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
