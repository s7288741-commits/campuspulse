import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/responsive.dart';
import '../../core/utils/time_format.dart';
import '../../core/widgets/live_feedback.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../state/actions.dart';
import '../../state/insight_providers.dart';
import '../../state/session_providers.dart';
import 'host_room_scope.dart';
import 'session_summary.dart';
import '../../core/utils/plural.dart';

class RoomDashboardScreen extends StatelessWidget {
  const RoomDashboardScreen({super.key, required this.roomId});
  final String roomId;

  @override
  Widget build(BuildContext context) => HostRoomScope(
    roomId: roomId,
    builder: (context, room) => _Dashboard(room: room),
  );
}

class _Dashboard extends ConsumerStatefulWidget {
  const _Dashboard({required this.room});
  final Room room;

  @override
  ConsumerState<_Dashboard> createState() => _DashboardState();
}

class _DashboardState extends ConsumerState<_Dashboard> {
  bool _copied = false;

  Future<void> _copy() async {
    if (!await copyOrShow(context, widget.room.code) || !mounted) return;
    setState(() => _copied = true);
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  Future<void> _endRoom() async {
    final ok = await ConfirmDialogs.endRoom(context);
    if (!ok || !mounted) return;
    if (AppConfig.isLive) {
      await runLive(context, (live) => live.endRoom(widget.room.id), ref: ref);
      return;
    }
    endRoom(ref, widget.room.id);
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final ended = room.status == RoomStatus.ended;
    final people = ref.watch(participantsForRoomProvider(room.id));
    final count = ref.watch(roomParticipantCountProvider(room.id));
    final polls = ref
        .watch(pollsProvider)
        .where((p) => p.roomId == room.id && p.status != PollStatus.draft)
        .toList();
    final votes = polls.fold<int>(0, (s, p) => s + p.totalVotes);
    final focus = ref.watch(focusPollProvider(room.id));

    final header = GlassCard(
      padding: EdgeInsets.all(context.isMobile ? 20 : 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusPill.room(room.status),
              const SizedBox(width: 14),
              Text(
                'Created ${timeAgo(room.createdAt)}',
                style: AppText.caption(),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            room.name,
            style: context.isMobile
                ? AppText.headlineSm(context)
                : AppText.headline(context),
          ),
          if (room.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(room.description, style: AppText.body()),
          ],
          const SizedBox(height: 22),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(room.code, style: AppText.code(30, spacing: 7)),
              if (!ended) ...[
                SecondaryButton(
                  label: _copied ? 'Copied' : 'Copy',
                  icon: _copied ? Icons.check_rounded : Icons.copy_rounded,
                  compact: true,
                  onPressed: _copy,
                ),
                SecondaryButton(
                  label: 'QR and share',
                  icon: Icons.qr_code_2_rounded,
                  compact: true,
                  onPressed: () => context.go(AppRoutes.hostShareRoom(room.id)),
                ),
                GhostButton(
                  label: 'End room',
                  icon: Icons.power_settings_new_rounded,
                  compact: true,
                  onPressed: _endRoom,
                ),
              ],
            ],
          ),
        ],
      ),
    );

    final participants = GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            'Participants \u00b7 $count',
            trailing: people.isEmpty
                ? null
                : GhostButton(
                    label: 'View all',
                    compact: true,
                    onPressed: () =>
                        context.go(AppRoutes.hostParticipants(room.id)),
                  ),
          ),
          if (people.isEmpty)
            const FeedbackPanel(FeedbackCase.noParticipants, compact: true)
          else ...[
            for (final p in people.reversed.take(6))
              ParticipantTile(participant: p),
            if (people.length > 6)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '+ ${people.length - 6} more',
                  style: AppText.caption(),
                ),
              ),
          ],
        ],
      ),
    );

    final pollPanel = GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            'Polls',
            trailing: polls.isEmpty
                ? null
                : GhostButton(
                    label: 'History',
                    compact: true,
                    onPressed: () => context.go(AppRoutes.hostHistory(room.id)),
                  ),
          ),
          if (polls.isEmpty)
            FeedbackPanel(
              FeedbackCase.noPolls,
              compact: true,
              actions: [
                if (!ended)
                  PrimaryButton(
                    label: 'Create a poll',
                    onPressed: () =>
                        context.go(AppRoutes.hostPollCreate(room.id)),
                  ),
              ],
            )
          else
            for (final p in polls) _PollRow(poll: p, roomId: room.id),
        ],
      ),
    );

    final stats = GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: Wrap(
        spacing: 48,
        runSpacing: 20,
        children: [
          StatTile(value: '$count', label: 'Participants'),
          StatTile(value: '${polls.length}', label: 'Polls'),
          StatTile(value: '$votes', label: 'Votes cast'),
        ],
      ),
    );

    return PageFrame(
      section: AppSection.host,
      roomId: room.id,
      child: Padding(
        padding: const EdgeInsets.only(top: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeIn(child: header),
            const SizedBox(height: 20),
            HostRoomTabs(roomId: room.id, current: 'overview'),
            if (ended) ...[
              const SizedBox(height: 20),
              FadeIn(child: SessionSummaryCard(room: room)),
            ],
            const SizedBox(height: 24),
            FadeIn(
              delay: const Duration(milliseconds: 120),
              child: Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  PrimaryButton(
                    label: 'New poll',
                    icon: Icons.add_rounded,
                    onPressed: ended
                        ? null
                        : () => context.go(AppRoutes.hostPollCreate(room.id)),
                  ),
                  SecondaryButton(
                    label: 'Participants',
                    icon: Icons.group_outlined,
                    onPressed: () =>
                        context.go(AppRoutes.hostParticipants(room.id)),
                  ),
                  SecondaryButton(
                    label: 'Poll history',
                    icon: Icons.history_rounded,
                    onPressed: () => context.go(AppRoutes.hostHistory(room.id)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            FadeIn(
              delay: const Duration(milliseconds: 170),
              child: GlassCard(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SectionHeader('The room'),
                    const SizedBox(height: 6),
                    RoomConstellation(
                      total: count,
                      lit: focus == null ? 0 : focus.totalVotes.clamp(0, count),
                      height: context.responsive(mobile: 190.0, desktop: 250.0),
                    ),
                    const SizedBox(height: 4),
                    ConstellationCaption(
                      total: count,
                      lit: focus?.totalVotes.clamp(0, count),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FadeIn(
              delay: const Duration(milliseconds: 220),
              child: context.isDesktop
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 4, child: participants),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 7,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              stats,
                              const SizedBox(height: 24),
                              pollPanel,
                            ],
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        stats,
                        const SizedBox(height: 20),
                        pollPanel,
                        const SizedBox(height: 20),
                        participants,
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PollRow extends StatelessWidget {
  const _PollRow({required this.poll, required this.roomId});
  final Poll poll;
  final String roomId;

  @override
  Widget build(BuildContext context) {
    final live = poll.status == PollStatus.live;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.go(
        live
            ? AppRoutes.hostPoll(roomId, poll.id)
            : AppRoutes.hostPollResults(roomId, poll.id),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    poll.question,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.serif(22, height: 1.15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${plural(poll.totalVotes, 'vote')} \u00b7 ${timeAgo(poll.createdAt)}',
                    style: AppText.caption(),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            StatusPill.poll(poll.status),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
