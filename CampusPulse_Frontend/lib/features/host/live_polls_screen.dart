import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_format.dart';
import '../../core/widgets/live_feedback.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../state/actions.dart';
import '../../state/session_providers.dart';
import 'host_room_scope.dart';
import '../../core/utils/plural.dart';

/// The host's control room for polls: what is live, what is waiting to be
/// revealed, and a way to start the next one.
class LivePollsScreen extends ConsumerWidget {
  const LivePollsScreen({super.key, required this.roomId});
  final String roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return HostRoomScope(
      roomId: roomId,
      builder: (context, room) {
        final ended = room.status == RoomStatus.ended;
        final polls = ref
            .watch(pollsProvider)
            .where((p) => p.roomId == room.id && p.status != PollStatus.draft)
            .toList();
        final live = polls.where((p) => p.status == PollStatus.live).toList();
        final waiting = polls
            .where((p) => p.status == PollStatus.closed)
            .toList();
        final saved =
            ref
                .watch(pollsProvider)
                .where(
                  (p) => p.roomId == room.id && p.status == PollStatus.draft,
                )
                .toList()
              ..sort(
                (a, b) => (int.tryParse(a.id) ?? 0).compareTo(
                  int.tryParse(b.id) ?? 0,
                ),
              );
        final revealed = polls
            .where((p) => p.status == PollStatus.revealed)
            .take(3)
            .toList();

        return PageFrame(
          section: AppSection.host,
          roomId: room.id,
          showBack: true,
          onBack: () => context.go(AppRoutes.hostRoom(room.id)),
          maxWidth: 900,
          child: Padding(
            padding: const EdgeInsets.only(top: 28, bottom: 56),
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
                          'LIVE POLLS',
                          style: AppText.label(color: AppColors.accent),
                        ),
                        const SizedBox(height: 12),
                        Text('Polls', style: AppText.headline(context)),
                        const SizedBox(height: 8),
                        Text(
                          'Launch, watch and reveal.',
                          style: AppText.lead(context),
                        ),
                      ],
                    ),
                    PrimaryButton(
                      label: 'New poll',
                      icon: Icons.add_rounded,
                      onPressed: ended
                          ? null
                          : () => context.go(AppRoutes.hostPollCreate(room.id)),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                HostRoomTabs(roomId: room.id, current: 'polls'),
                const SizedBox(height: 26),
                if (ended)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 20),
                    child: InlineBanner(
                      tone: FeedbackTone.info,
                      message: 'This room has ended. Past polls are in Poll history.',
                    ),
                  ),
                const SectionHeader('Live now'),
                const SizedBox(height: 12),
                if (live.isEmpty)
                  GlassCard(
                    child: EmptyState(
                      icon: Icons.bolt_outlined,
                      title: 'No poll is live',
                      message: ended ? 'The room has ended.' : 'Create a poll and launch it to start collecting answers.',
                      actionLabel: ended ? null : 'Create a poll',
                      onAction: ended
                          ? null
                          : () => context.go(AppRoutes.hostPollCreate(room.id)),
                      compact: true,
                    ),
                  )
                else
                  for (final p in live) _LiveCard(poll: p, roomId: room.id),
                if (waiting.isNotEmpty) ...[
                  const SizedBox(height: 32),
                  const SectionHeader('Waiting to be revealed'),
                  const SizedBox(height: 12),
                  for (final p in waiting)
                    _WaitingCard(poll: p, roomId: room.id, ended: ended),
                ],
                if (saved.isNotEmpty && !ended && AppConfig.isLive) ...[
                  const SizedBox(height: 32),
                  SectionHeader('Saved for later (${saved.length})'),
                  const SizedBox(height: 6),
                  Text(
                    'They start in this order with \u201cNext poll\u201d on '
                    'the results screen, or start one now.',
                    style: AppText.caption(),
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < saved.length; i++)
                    _SavedRow(
                      poll: saved[i],
                      position: i + 1,
                      liveNow: live.isNotEmpty,
                    ),
                ],
                if (revealed.isNotEmpty) ...[
                  const SizedBox(height: 32),
                  SectionHeader(
                    'Recently revealed',
                    trailing: GhostButton(
                      label: 'All history',
                      compact: true,
                      onPressed: () =>
                          context.go(AppRoutes.hostHistory(room.id)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final p in revealed) _PastRow(poll: p, roomId: room.id),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LiveCard extends ConsumerWidget {
  const _LiveCard({required this.poll, required this.roomId});
  final Poll poll;
  final String roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.watch(roomParticipantCountProvider(roomId));
    return GlassCard(
      highlight: true,
      padding: const EdgeInsets.all(24),
      onTap: () => context.go(AppRoutes.hostPoll(roomId, poll.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusPill.poll(poll.status),
              const Spacer(),
              if (poll.timer != null) PollCountdown(poll: poll, compact: true),
            ],
          ),
          const SizedBox(height: 16),
          Text(poll.question, style: AppText.serif(26, height: 1.2)),
          const SizedBox(height: 18),
          ParticipationBar(voted: poll.totalVotes, total: people),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Open controls',
            icon: Icons.tune_rounded,
            compact: true,
            onPressed: () => context.go(AppRoutes.hostPoll(roomId, poll.id)),
          ),
        ],
      ),
    );
  }
}

class _WaitingCard extends ConsumerWidget {
  const _WaitingCard({
    required this.poll,
    required this.roomId,
    required this.ended,
  });
  final Poll poll;
  final String roomId;
  final bool ended;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(poll.question, style: AppText.serif(22, height: 1.2)),
            const SizedBox(height: 6),
            Text(
              '${plural(poll.totalVotes, 'vote')} \u00b7 voting closed',
              style: AppText.caption(),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                PrimaryButton(
                  label: 'Reveal results',
                  icon: Icons.visibility_outlined,
                  compact: true,
                  onPressed: ended
                      ? null
                      : () async {
                          if (AppConfig.isLive) {
                            final done = await runLive(
                              context,
                              (live) => live.revealResults(poll),
                              ref: ref,
                            );
                            if (!done || !context.mounted) return;
                          } else {
                            revealResults(ref, poll.id);
                          }
                          context.go(
                            AppRoutes.hostPollResults(roomId, poll.id),
                          );
                        },
                ),
                SecondaryButton(
                  label: 'Preview',
                  compact: true,
                  onPressed: () =>
                      context.go(AppRoutes.hostPollResults(roomId, poll.id)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PastRow extends StatelessWidget {
  const _PastRow({required this.poll, required this.roomId});
  final Poll poll;
  final String roomId;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.go(AppRoutes.hostPollResults(roomId, poll.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    poll.question,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.sans(
                      15,
                      color: AppColors.text,
                      weight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${plural(poll.totalVotes, 'vote')} \u00b7 ${timeAgo(poll.createdAt)}',
                    style: AppText.caption(),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

/// A saved draft, with a button to start it now.
class _SavedRow extends ConsumerStatefulWidget {
  const _SavedRow({
    required this.poll,
    required this.position,
    required this.liveNow,
  });
  final Poll poll;
  final int position;
  final bool liveNow;

  @override
  ConsumerState<_SavedRow> createState() => _SavedRowState();
}

class _SavedRowState extends ConsumerState<_SavedRow> {
  bool _busy = false;

  Future<void> _start() async {
    if (_busy) return;
    if (widget.liveNow && !await ConfirmDialogs.replaceLivePoll(context)) {
      return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    Poll? started;
    final ok = await runLive(context, (live) async {
      started = await live.startDraft(widget.poll);
    }, ref: ref);
    if (!mounted) return;
    setState(() => _busy = false);
    final s = started;
    if (ok && s != null) context.go(AppRoutes.hostPoll(s.roomId, s.id));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Text('${widget.position}.', style: AppText.caption()),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.poll.question,
                style: AppText.body(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
            GhostButton(
              label: 'Start',
              compact: true,
              onPressed: _busy ? null : _start,
            ),
          ],
        ),
      ),
    );
  }
}
