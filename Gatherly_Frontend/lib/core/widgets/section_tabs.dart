import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/qa_providers.dart';
import '../../data/models.dart';
import '../../state/session_providers.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class TabItem {
  const TabItem(this.id, this.label, this.icon, this.route, {this.badge = 0});
  final String id;
  final String label;
  final IconData icon;
  final String route;
  final int badge;
}

/// Quiet, scrollable tab row that moves between the sections of a room.
/// The selected tab is underlined in gold; a badge counts items needing
/// attention (for example, questions waiting for the host).
class SectionTabs extends StatefulWidget {
  const SectionTabs({super.key, required this.items, required this.current});

  final List<TabItem> items;
  final String current;

  @override
  State<SectionTabs> createState() => _SectionTabsState();
}

class _SectionTabsState extends State<SectionTabs> {
  final _selectedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _revealSelected();
  }

  @override
  void didUpdateWidget(SectionTabs old) {
    super.didUpdateWidget(old);
    if (old.current != widget.current) _revealSelected();
  }

  /// On narrow screens the current tab can start off screen. Scroll to it.
  void _revealSelected() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _selectedKey.currentContext;
      if (ctx == null || !mounted) return;
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.5,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final item in widget.items)
              KeyedSubtree(
                key: item.id == widget.current ? _selectedKey : null,
                child: _Tab(
                  item: item,
                  selected: item.id == widget.current,
                  onTap: item.id == widget.current
                      ? null
                      : () => context.go(item.route),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.item, required this.selected, this.onTap});
  final TabItem item;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.accentLight : AppColors.textMuted;
    return Semantics(
      button: true,
      selected: selected,
      label: item.badge > 0
          ? '${item.label}, ${item.badge} need attention'
          : item.label,
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? AppColors.accent : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.icon, size: 17, color: color),
              const SizedBox(width: 8),
              Text(
                item.label,
                style: AppText.sans(
                  14,
                  color: color,
                  weight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              if (item.badge > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    color: AppColors.ember,
                  ),
                  child: Text(
                    '${item.badge}',
                    style: AppText.code(
                      11,
                      color: AppColors.night,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Sections of a room for the host.
class HostRoomTabs extends ConsumerWidget {
  const HostRoomTabs({super.key, required this.roomId, required this.current});
  final String roomId;
  final String current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingQuestionCountProvider(roomId));
    final liveNow = ref
        .watch(pollsProvider)
        .where((p) => p.roomId == roomId && p.status == PollStatus.live)
        .length;
    return SectionTabs(
      current: current,
      items: [
        TabItem(
          'overview',
          'Overview',
          Icons.dashboard_outlined,
          AppRoutes.hostRoom(roomId),
        ),
        TabItem(
          'participants',
          'Participants',
          Icons.groups_2_outlined,
          AppRoutes.hostParticipants(roomId),
        ),
        TabItem(
          'polls',
          'Live polls',
          Icons.bolt_outlined,
          AppRoutes.hostPolls(roomId),
          badge: liveNow,
        ),
        TabItem(
          'qa',
          'Q&A',
          Icons.forum_outlined,
          AppRoutes.hostQa(roomId),
          badge: pending,
        ),
        TabItem(
          'leaderboard',
          'Leaderboard',
          Icons.emoji_events_outlined,
          AppRoutes.hostLeaderboard(roomId),
        ),
        TabItem(
          'analytics',
          'Analytics',
          Icons.insights_outlined,
          AppRoutes.hostAnalytics(roomId),
        ),
        TabItem(
          'history',
          'Poll history',
          Icons.history_rounded,
          AppRoutes.hostHistory(roomId),
        ),
      ],
    );
  }
}

/// Sections of a room for a participant. A live poll gets its own tab so it
/// is never more than one tap away.
class ParticipantTabs extends ConsumerWidget {
  const ParticipantTabs({
    super.key,
    required this.roomId,
    required this.current,
  });
  final String roomId;
  final String current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Poll? live;
    for (final p in ref.watch(pollsProvider)) {
      if (p.roomId == roomId && p.status == PollStatus.live) live = p;
    }
    final off = ref.watch(leaderboardOffProvider).contains(roomId);
    return SectionTabs(
      current: current,
      items: [
        TabItem(
          'room',
          'Room',
          Icons.hourglass_empty_rounded,
          AppRoutes.participantWaiting(roomId),
        ),
        if (live != null)
          TabItem(
            'poll',
            'Live poll',
            Icons.how_to_vote_outlined,
            AppRoutes.participantPoll(live.id),
            badge: 1,
          ),
        TabItem(
          'qa',
          'Q&A',
          Icons.forum_outlined,
          AppRoutes.participantQa(roomId),
        ),
        if (!off)
          TabItem(
            'leaderboard',
            'Leaderboard',
            Icons.emoji_events_outlined,
            AppRoutes.participantLeaderboard(roomId),
          ),
      ],
    );
  }
}
