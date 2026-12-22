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
import '../../state/session_providers.dart';

class HostHomeScreen extends ConsumerWidget {
  const HostHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Live mode: only rooms this device hosts, not rooms looked up to join.
    final hosted = ref.watch(hostedRoomIdsProvider);
    final rooms = [
      for (final r in ref.watch(roomsProvider))
        if (!AppConfig.isLive || hosted.contains(r.id)) r,
    ];
    // Saved polls have not run yet.
    final ids = {for (final r in rooms) r.id};
    final polls = [
      for (final p in ref.watch(pollsProvider))
        if (ids.contains(p.roomId) && p.status != PollStatus.draft) p,
    ];
    final active = rooms.where((r) => r.status != RoomStatus.ended).toList();
    final past = rooms.where((r) => r.status == RoomStatus.ended).toList();
    final reached = rooms.fold<int>(
      0,
      (sum, r) => sum + ref.watch(roomParticipantCountProvider(r.id)),
    );

    Widget roomGrid(List<Room> list, {bool highlight = false}) =>
        ResponsiveGrid(
          desktop: 3,
          children: [
            for (final r in list)
              RoomCard(
                room: r,
                highlight: highlight,
                participantCount: ref.watch(roomParticipantCountProvider(r.id)),
                onTap: () => context.go(AppRoutes.hostRoom(r.id)),
              ),
          ],
        );

    return PageFrame(
      section: AppSection.host,
      child: Padding(
        padding: const EdgeInsets.only(top: 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeIn(
              child: Text(
                'WELCOME BACK',
                style: AppText.label(color: AppColors.accent, spacing: 4),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              runSpacing: 20,
              spacing: 24,
              children: [
                FadeIn(
                  delay: const Duration(milliseconds: 80),
                  child: Text(
                    'Your rooms',
                    style: AppText.display(context).copyWith(
                      fontSize: context.responsive(mobile: 44.0, desktop: 68.0),
                    ),
                  ),
                ),
                PrimaryButton(
                  label: 'Create a new room',
                  icon: Icons.add_rounded,
                  onPressed: () => context.go(AppRoutes.hostCreateRoom),
                ),
              ],
            ),
            const SizedBox(height: 36),
            FadeIn(
              delay: const Duration(milliseconds: 180),
              child: GlassCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 28,
                ),
                child: Wrap(
                  spacing: 56,
                  runSpacing: 24,
                  children: [
                    StatTile(value: '${rooms.length}', label: 'Rooms hosted'),
                    StatTile(value: '$reached', label: 'People reached'),
                    StatTile(value: '${polls.length}', label: 'Polls run'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 48),
            const SectionHeader('Active rooms'),
            if (active.isEmpty)
              GlassCard(
                child: EmptyState(
                  icon: Icons.meeting_room_outlined,
                  title: 'No active rooms',
                  message: 'Create a room to start gathering responses.',
                  actionLabel: 'Create a room',
                  onAction: () => context.go(AppRoutes.hostCreateRoom),
                ),
              )
            else
              roomGrid(active, highlight: true),
            const SizedBox(height: 48),
            const SectionHeader('Recent rooms'),
            if (past.isEmpty)
              GlassCard(
                child: EmptyState(
                  icon: Icons.history_rounded,
                  title: 'Nothing here yet',
                  message: 'Rooms you\u2019ve ended will be kept here.',
                  compact: true,
                ),
              )
            else
              roomGrid(past),
          ],
        ),
      ),
    );
  }
}
