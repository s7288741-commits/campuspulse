import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/responsive.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../domain/analytics.dart';
import '../../state/insight_providers.dart';
import 'export_sheet.dart';
import 'host_room_scope.dart';

/// Shown while the first figures load (never displayed as numbers).
const _nothingYet = SessionAnalytics(
  totalParticipants: 0,
  activeParticipants: 0,
  totalPolls: 0,
  totalVotes: 0,
  avgResponseRate: 0,
  engagementRate: 0,
  pollStats: [],
  answersPerParticipant: [0],
);

/// Session analytics: totals, charts, a per-poll inspector and CSV export.
class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key, required this.roomId});
  final String roomId;

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsState();
}

class _AnalyticsState extends ConsumerState<AnalyticsScreen> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    return HostRoomScope(
      roomId: widget.roomId,
      builder: (context, room) {
        final async = ref.watch(roomAnalyticsProvider(room.id));
        final ready = async.hasValue;
        final a = async.value ?? _nothingYet;
        final stats = a.pollStats;
        final selected = stats.isEmpty
            ? null
            : stats.firstWhere(
                (s) => s.poll.id == _selected,
                orElse: () => stats.last,
              );
        final desktop = context.isDesktop;

        Widget pair(Widget x, Widget y) => desktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: x),
                  const SizedBox(width: 20),
                  Expanded(child: y),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [x, const SizedBox(height: 20), y],
              );

        return PageFrame(
          section: AppSection.host,
          roomId: room.id,
          showBack: true,
          onBack: () => context.go(AppRoutes.hostRoom(room.id)),
          maxWidth: 1100,
          child: Padding(
            padding: const EdgeInsets.only(top: 28, bottom: 64),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 20,
                  runSpacing: 16,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SESSION ANALYTICS',
                          style: AppText.label(
                            color: AppColors.accent,
                            spacing: 4,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text('Analytics', style: AppText.headline(context)),
                        const SizedBox(height: 8),
                        Text(room.name, style: AppText.lead(context)),
                      ],
                    ),
                    PrimaryButton(
                      label: 'Export data',
                      icon: Icons.download_rounded,
                      onPressed: () => showExportSheet(context, room),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                HostRoomTabs(roomId: room.id, current: 'analytics'),
                const SizedBox(height: 20),
                InlineBanner(
                  message: AppConfig.isLive
                      ? 'Counted by the server from stored answers. The numbers update as people answer.'
                      : 'Demo data. These figures are calculated from this device\u2019s mock session. Real numbers will come from stored session data on the server.',
                  icon: AppConfig.isLive
                      ? Icons.cloud_done_outlined
                      : Icons.science_outlined,
                ),
                const SizedBox(height: 28),
                if (!ready && async.hasError)
                  ErrorState(
                    title: 'Analytics could not load',
                    message: 'The server did not answer. Check your connection and try again.',
                    onRetry: () =>
                        ref.invalidate(serverAnalyticsProvider(room.id)),
                  )
                else if (!ready)
                  const LoadingView(label: 'Counting answers on the server')
                else if (a.isEmpty)
                  EmptyState(
                    icon: Icons.insights_outlined,
                    title: 'No polls to analyse yet',
                    message: 'Launch a poll and the numbers appear here as people answer.',
                    actionLabel: room.status == RoomStatus.ended
                        ? null
                        : 'Create a poll',
                    onAction: room.status == RoomStatus.ended
                        ? null
                        : () => context.go(AppRoutes.hostPollCreate(room.id)),
                  )
                else ...[
                  FadeIn(
                    child: ResponsiveGrid(
                      mobile: 2,
                      tablet: 3,
                      desktop: 5,
                      gap: 16,
                      children: [
                        MetricCard(
                          value: '${a.totalParticipants}',
                          label: 'People',
                        ),
                        MetricCard(
                          value: '${a.totalPolls}',
                          label: 'Polls run',
                        ),
                        MetricCard(value: '${a.totalVotes}', label: 'Votes'),
                        MetricCard(
                          value: percentLabel(a.avgResponseRate),
                          label: 'Avg response',
                          hint: 'Mean of each poll\u2019s response rate',
                        ),
                        MetricCard(
                          value: percentLabel(a.engagementRate),
                          label: 'Engaged',
                          hint:
                              '${a.activeParticipants} of ${a.totalParticipants} answered at least one poll',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  pair(
                    ChartCard(
                      title: 'Response rate by poll',
                      caption: 'Share of the room that answered each poll.',
                      child: ResponseRateChart(stats: stats),
                    ),
                    ChartCard(
                      title: 'Participation trend',
                      caption:
                          'Does engagement hold up as the session goes on?',
                      child: ParticipationTrend(stats: stats),
                    ),
                  ),
                  const SizedBox(height: 20),
                  pair(
                    ChartCard(
                      title: 'Poll comparison',
                      caption: 'Answered and unanswered, side by side.',
                      child: PollComparisonChart(stats: stats),
                    ),
                    ChartCard(
                      title: 'Participant engagement',
                      caption: 'How many polls each person answered.',
                      child: EngagementHistogram(analytics: a),
                    ),
                  ),
                  const SizedBox(height: 36),
                  Text(
                    'POLL DETAILS',
                    style: AppText.label(
                      color: AppColors.textMuted,
                      size: 11,
                      spacing: 2.6,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final s in stats)
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: _PollChip(
                              stat: s,
                              selected: s.poll.id == selected!.poll.id,
                              onTap: () =>
                                  setState(() => _selected = s.poll.id),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _PollInspector(stat: selected!),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PollChip extends StatelessWidget {
  const _PollChip({
    required this.stat,
    required this.selected,
    required this.onTap,
  });
  final PollStat stat;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Poll ${stat.number}: ${stat.poll.question}',
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.line,
            ),
            color: selected
                ? AppColors.accent.withValues(alpha: 0.16)
                : Colors.white.withValues(alpha: 0.04),
          ),
          child: Text(
            'Poll ${stat.number}',
            style: AppText.sans(
              13.5,
              color: selected ? AppColors.accentLight : AppColors.textMuted,
              weight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _PollInspector extends StatelessWidget {
  const _PollInspector({required this.stat});
  final PollStat stat;

  @override
  Widget build(BuildContext context) {
    final poll = stat.poll;
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StatusPill.poll(poll.status),
            const SizedBox(width: 12),
            Text('Poll ${stat.number}', style: AppText.caption()),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          poll.question,
          style: AppText.serif(26, height: 1.15, color: AppColors.text),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 32,
          runSpacing: 16,
          children: [
            StatTile(value: '${stat.votes}', label: 'TOTAL VOTES'),
            StatTile(
              value: percentLabel(stat.responseRate),
              label: 'PARTICIPATION',
            ),
            StatTile(value: '${stat.unanswered}', label: 'DID NOT ANSWER'),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Unanswered is a head count only. Names are not shown.',
          style: AppText.caption(),
        ),
      ],
    );

    final distribution = stat.votes == 0
        ? const EmptyState(
            icon: Icons.how_to_vote_outlined,
            title: 'No votes on this poll',
            compact: true,
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResultsBarChart(poll: poll, height: 190),
              const SizedBox(height: 24),
              ResultsRows(poll: poll),
            ],
          );

    return GlassCard(
      padding: const EdgeInsets.all(26),
      child: context.isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: details),
                const SizedBox(width: 36),
                Expanded(flex: 6, child: distribution),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [details, const SizedBox(height: 28), distribution],
            ),
    );
  }
}
