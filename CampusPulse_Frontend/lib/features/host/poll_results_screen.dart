import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/responsive.dart';
import '../../core/widgets/live_feedback.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../state/session_providers.dart';
import '../../core/utils/plural.dart';
import 'host_room_scope.dart';

/// Host view of a poll's results: chart, ranking, participation.
class PollResultsScreen extends ConsumerWidget {
  const PollResultsScreen({
    super.key,
    required this.roomId,
    required this.pollId,
  });
  final String roomId;
  final String pollId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final poll = ref.watch(
      pollsProvider.select((list) {
        for (final p in list) {
          if (p.id == pollId) return p;
        }
        return null;
      }),
    );
    return HostRoomScope(
      roomId: roomId,
      builder: (context, room) {
        if (poll == null || poll.roomId != room.id) {
          return PageFrame(
            section: AppSection.host,
            roomId: room.id,
            showBack: true,
            onBack: () => context.go(AppRoutes.hostHistory(room.id)),
            maxWidth: 760,
            child: FeedbackPanel(
              FeedbackCase.pollNotActive,
              actions: [
                PrimaryButton(
                  label: 'Poll history',
                  onPressed: () => context.go(AppRoutes.hostHistory(room.id)),
                ),
              ],
            ),
          );
        }
        return _Body(room: room, poll: poll);
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.room, required this.poll});
  final Room room;
  final Poll poll;

  @override
  Widget build(BuildContext context) {
    final desktop = context.isDesktop;
    final live = poll.status == PollStatus.live;
    final ended = room.status == RoomStatus.ended;

    final chartCard = GlassCard(
      padding: const EdgeInsets.fromLTRB(20, 28, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 20),
            child: Text(
              'VOTES PER ANSWER',
              style: AppText.label(color: AppColors.textMuted, size: 11),
            ),
          ),
          ResultsBarChart(poll: poll, height: desktop ? 280 : 220),
        ],
      ),
    );

    final rankCard = GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RANKING',
            style: AppText.label(color: AppColors.textMuted, size: 11),
          ),
          const SizedBox(height: 20),
          ResultsRows(poll: poll),
        ],
      ),
    );

    final statsCard = GlassCard(
      child: Row(
        children: [
          ParticipationDonut(poll: poll, size: 110),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatTile(value: '${poll.totalVotes}', label: 'VOTES CAST'),
                const SizedBox(height: 14),
                Text(
                  poll.eligible > 0
                      ? 'of ${poll.eligible} in the room when it launched'
                      : 'participation',
                  style: AppText.caption(),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return PageFrame(
      section: AppSection.host,
      roomId: room.id,
      showBack: true,
      onBack: () => context.go(AppRoutes.hostHistory(room.id)),
      maxWidth: 1000,
      child: Padding(
        padding: const EdgeInsets.only(top: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                StatusPill.poll(poll.status),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    room.name,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(poll.question, style: AppText.headline(context)),
            const SizedBox(height: 22),
            if (live)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: InlineBanner(
                  tone: FeedbackTone.info,
                  message:
                      'This poll is still live, so these numbers keep moving.',
                ),
              ),
            if (poll.status == PollStatus.closed)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: InlineBanner(
                  tone: FeedbackTone.info,
                  message: 'Closed. Final results are shown below.',
                ),
              ),
            if (poll.totalVotes == 0)
              const EmptyState(
                icon: Icons.how_to_vote_outlined,
                title: 'No votes yet',
                message: 'Results will appear here as people answer.',
              )
            else ...[
              _Winner(poll: poll),
              const SizedBox(height: 24),
              if (desktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: chartCard),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          statsCard,
                          const SizedBox(height: 24),
                          rankCard,
                        ],
                      ),
                    ),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    statsCard,
                    const SizedBox(height: 20),
                    chartCard,
                    const SizedBox(height: 20),
                    rankCard,
                  ],
                ),
            ],
            const SizedBox(height: 36),
            Wrap(
              spacing: 14,
              runSpacing: 12,
              children: [
                if (live)
                  PrimaryButton(
                    label: 'Manage poll',
                    icon: Icons.tune_rounded,
                    onPressed: () =>
                        context.go(AppRoutes.hostPoll(room.id, poll.id)),
                  )
                else if (!ended)
                  _NextPollButton(poll: poll),
                SecondaryButton(
                  label: 'Poll history',
                  onPressed: () => context.go(AppRoutes.hostHistory(room.id)),
                ),
                GhostButton(
                  label: 'Back to room',
                  onPressed: () => context.go(AppRoutes.hostRoom(room.id)),
                ),
              ],
            ),
            const SizedBox(height: 56),
          ],
        ),
      ),
    );
  }
}

class _Winner extends StatelessWidget {
  const _Winner({required this.poll});
  final Poll poll;

  @override
  Widget build(BuildContext context) {
    final (label, figure) = winnerLabels(poll);
    return GlassCard(
      highlight: true,
      child: Row(
        children: [
          const Icon(
            Icons.emoji_events_outlined,
            color: AppColors.accent,
            size: 30,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppText.label(color: AppColors.accent, size: 11),
                ),
                const SizedBox(height: 6),
                Text(
                  resultHeadline(poll),
                  style: AppText.serif(
                    context.responsive(
                      mobile: 26.0,
                      tablet: 30.0,
                      desktop: 32.0,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (figure != null)
            Text(figure, style: AppText.code(28, weight: FontWeight.w300)),
        ],
      ),
    );
  }
}

/// The small label and the figure on the headline card, per kind of poll.
/// Never reads past the end of a list: a word cloud has no options, and a
/// poll can have options but no votes.
@visibleForTesting
(String, String?) winnerLabels(Poll poll) {
  switch (poll.kind) {
    case PollKind.quiz:
      final right = poll.correctOption;
      if (right == null) return ('ANSWERS ARE HIDDEN', null);
      return ('RIGHT ANSWER', '${percentLabel(poll.share(right))} right');
    case PollKind.rating:
      return ('AVERAGE RATING', null);
    case PollKind.wordCloud:
      if (poll.words.isEmpty) return ('TOP WORD', null);
      return ('TOP WORD', plural(poll.words.first.count, 'person', 'people'));
    case PollKind.choice:
    case PollKind.multiChoice:
      final leaders = poll.leaders;
      if (leaders.isEmpty) return ('LEADING ANSWER', null);
      return (
        leaders.length > 1 ? 'LEADING · TIED' : 'LEADING ANSWER',
        percentLabel(poll.share(leaders.first)),
      );
  }
}

/// After a poll: starts the next saved draft (live mode), or opens the
/// creator when nothing is saved. Shows what comes next so the host is
/// never surprised.
class _NextPollButton extends ConsumerStatefulWidget {
  const _NextPollButton({required this.poll});
  final Poll poll;

  @override
  ConsumerState<_NextPollButton> createState() => _NextPollButtonState();
}

class _NextPollButtonState extends ConsumerState<_NextPollButton> {
  bool _busy = false;

  Future<void> _startNext() async {
    if (_busy) return;
    setState(() => _busy = true);
    Poll? started;
    final ok = await runLive(context, (live) async {
      started = await live.startNextPoll(widget.poll);
    }, ref: ref);
    if (!mounted) return;
    setState(() => _busy = false);
    final next = started;
    if (ok && next != null) {
      context.go(AppRoutes.hostPoll(widget.poll.roomId, next.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomId = widget.poll.roomId;
    final queued =
        ref
            .watch(pollsProvider)
            .where((p) => p.roomId == roomId && p.status == PollStatus.draft)
            .toList()
          ..sort((a, b) => _order(a.id).compareTo(_order(b.id)));

    if (!AppConfig.isLive || queued.isEmpty) {
      return PrimaryButton(
        label: 'New poll',
        icon: Icons.add_rounded,
        onPressed: () => context.go(AppRoutes.hostPollCreate(roomId)),
      );
    }
    final more = queued.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        PrimaryButton(
          label: 'Next poll',
          icon: Icons.skip_next_rounded,
          loading: _busy,
          onPressed: _startNext,
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            'Up next: ${queued.first.question}'
            '${more > 0 ? ' (+${plural(more, 'more saved poll')})' : ''}',
            style: AppText.caption(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// Saved drafts start oldest first, as on the server.
  static int _order(String id) => int.tryParse(id) ?? 0;
}
