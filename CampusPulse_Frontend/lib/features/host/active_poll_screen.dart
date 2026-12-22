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
import '../../state/actions.dart';
import '../../state/session_providers.dart';
import 'host_room_scope.dart';

class ActivePollScreen extends ConsumerWidget {
  const ActivePollScreen({
    super.key,
    required this.roomId,
    required this.pollId,
  });
  final String roomId;
  final String pollId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return HostRoomScope(
      roomId: roomId,
      builder: (context, room) {
        final poll = ref.watch(
          pollsProvider.select((list) {
            for (final p in list) {
              if (p.id == pollId && p.roomId == roomId) return p;
            }
            return null;
          }),
        );
        if (poll == null) {
          return PageFrame(
            section: AppSection.host,
            roomId: room.id,
            child: FeedbackPanel(
              FeedbackCase.pollNotActive,
              actions: [
                PrimaryButton(
                  label: 'Back to room',
                  onPressed: () => context.go(AppRoutes.hostRoom(room.id)),
                ),
              ],
            ),
          );
        }
        return _ActivePoll(room: room, poll: poll);
      },
    );
  }
}

class _ActivePoll extends ConsumerWidget {
  const _ActivePoll({required this.room, required this.poll});
  final Room room;
  final Poll poll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.watch(participantsForRoomProvider(room.id));
    // Live mode: the server reports how many voted, never who, so the
    // host sees a count of people still to vote instead of their names.
    final voted = AppConfig.isLive
        ? poll.totalVotes
        : people.where((p) => p.hasVoted).length;
    final waiting = AppConfig.isLive
        ? const <Participant>[]
        : people.where((p) => !p.hasVoted).toList();
    final stillToVote = (people.length - voted).clamp(0, people.length);
    final live = poll.status == PollStatus.live;

    Future<void> endThisPoll() async {
      final ok = await ConfirmDialogs.endPoll(context);
      if (!ok || !context.mounted) return;
      if (AppConfig.isLive) {
        final done = await runLive(
          context,
          (live) => live.endPoll(poll),
          ref: ref,
        );
        if (!done || !context.mounted) return;
      } else {
        endPoll(ref, poll.id);
      }
      context.go(AppRoutes.hostRoom(room.id));
    }

    void reveal() {
      if (AppConfig.isLive) {
        runLive(context, (live) => live.revealResults(poll), ref: ref).then((
          done,
        ) {
          if (done && context.mounted) {
            context.go(AppRoutes.hostPollResults(room.id, poll.id));
          }
        });
        return;
      }
      revealResults(ref, poll.id);
      context.go(AppRoutes.hostPollResults(room.id, poll.id));
    }

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StatusPill.poll(poll.status),
            const SizedBox(width: 14),
            Text(room.name, style: AppText.caption()),
          ],
        ),
        const SizedBox(height: 20),
        Text(poll.question, style: AppText.headline(context)),
      ],
    );

    final progress = GlassCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ParticipationBar(voted: voted, total: people.length),
          const SizedBox(height: 28),
          Text(
            'STILL TO VOTE',
            style: AppText.label(
              size: 11.5,
              color: AppColors.textMuted,
              spacing: 2.8,
            ),
          ),
          const SizedBox(height: 14),
          if (AppConfig.isLive && stillToVote > 0)
            Text(
              '$stillToVote of ${people.length} still to vote. Names stay '
              'private.',
              style: AppText.body(color: AppColors.text),
            )
          else if (waiting.isEmpty)
            Row(
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppColors.success,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  'Everyone has voted.',
                  style: AppText.body(color: AppColors.text),
                ),
              ],
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final p in waiting.take(10))
                  Chip(
                    avatar: AvatarBadge(name: p.nickname, size: 24),
                    label: Text(p.nickname),
                    labelStyle: AppText.sans(13, color: AppColors.text),
                    backgroundColor: Colors.white.withValues(alpha: 0.06),
                    side: BorderSide(color: AppColors.line),
                    shape: const StadiumBorder(),
                  ),
                if (waiting.length > 10)
                  Chip(
                    label: Text('+${waiting.length - 10} more'),
                    labelStyle: AppText.sans(13, color: AppColors.textMuted),
                    backgroundColor: Colors.transparent,
                    side: BorderSide(color: AppColors.line),
                    shape: const StadiumBorder(),
                  ),
              ],
            ),
        ],
      ),
    );

    final timerCard = poll.timer != null
        ? GlassCard(
            padding: const EdgeInsets.all(24),
            child: Wrap(
              spacing: 28,
              runSpacing: 18,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PollCountdown(poll: poll, size: 150),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'VOTING TIMER',
                      style: AppText.label(
                        size: 11.5,
                        color: AppColors.textMuted,
                        spacing: 2.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      live
                          ? (poll.timer!.isPaused
                                ? 'Paused. Voting is on hold for everyone.'
                                : 'Voting closes by itself when this reaches zero.')
                          : 'Voting is closed.',
                      style: AppText.body(),
                    ),
                    if (live) ...[
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          SecondaryButton(
                            label: poll.timer!.isPaused ? 'Resume' : 'Pause',
                            icon: poll.timer!.isPaused
                                ? Icons.play_arrow_rounded
                                : Icons.pause_rounded,
                            compact: true,
                            onPressed: () => AppConfig.isLive
                                ? runLive(
                                    context,
                                    (live) => poll.timer!.isPaused
                                        ? live.resumeTimer(poll)
                                        : live.pauseTimer(poll),
                                    ref: ref,
                                  )
                                : poll.timer!.isPaused
                                ? resumeTimer(ref, poll.id)
                                : pauseTimer(ref, poll.id),
                          ),
                          GhostButton(
                            label: 'End voting now',
                            icon: Icons.stop_rounded,
                            compact: true,
                            onPressed: endThisPoll,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ],
            ),
          )
        : live
        ? GlassCard(
            padding: const EdgeInsets.all(20),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Icon(Icons.timer_outlined, color: AppColors.textMuted),
                Text('No timer on this poll.', style: AppText.body()),
                for (final s in const [30, 60, 120])
                  SecondaryButton(
                    label: s < 60 ? 'Start ${s}s' : 'Start ${s ~/ 60} min',
                    compact: true,
                    onPressed: () => AppConfig.isLive
                        ? runLive(
                            context,
                            (live) => live.startTimer(poll, s),
                            ref: ref,
                          )
                        : startTimer(ref, poll.id, s),
                  ),
              ],
            ),
          )
        : null;

    final options = GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            poll.kind == PollKind.choice ? 'Answer options' : poll.kind.label,
          ),
          if (poll.kind == PollKind.wordCloud)
            Text(
              'People answer with a word or a short phrase.',
              style: AppText.body(),
            ),
          if (poll.kind == PollKind.multiChoice)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'People can pick more than one.',
                style: AppText.caption(),
              ),
            ),
          for (var i = 0; i < poll.options.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == poll.options.length - 1 ? 0 : 10,
              ),
              child: PollOptionCard(
                index: i,
                label: poll.options[i].label,
                compact: true,
              ),
            ),
          const SizedBox(height: 14),
          Text(
            poll.kind == PollKind.quiz
                ? 'Counts and the right answer stay hidden from everyone '
                      'until you reveal.'
                : 'Counts stay hidden from participants until you reveal.',
            style: AppText.caption(),
          ),
        ],
      ),
    );

    final actions = Wrap(
      spacing: 14,
      runSpacing: 14,
      children: [
        if (live) ...[
          PrimaryButton(
            label: 'Reveal results',
            icon: Icons.visibility_outlined,
            onPressed: voted == 0 ? null : reveal,
          ),
          SecondaryButton(label: 'End poll', onPressed: endThisPoll),
        ] else if (poll.status == PollStatus.closed) ...[
          PrimaryButton(
            label: 'Reveal results',
            icon: Icons.visibility_outlined,
            onPressed: poll.totalVotes == 0 ? null : reveal,
          ),
          SecondaryButton(
            label: 'Preview results',
            onPressed: () =>
                context.go(AppRoutes.hostPollResults(room.id, poll.id)),
          ),
        ] else
          PrimaryButton(
            label: 'View results',
            onPressed: () =>
                context.go(AppRoutes.hostPollResults(room.id, poll.id)),
          ),
        GhostButton(
          label: 'Return to room',
          onPressed: () => context.go(AppRoutes.hostRoom(room.id)),
        ),
      ],
    );

    return PageFrame(
      section: AppSection.host,
      roomId: room.id,
      showBack: true,
      onBack: () => context.go(AppRoutes.hostRoom(room.id)),
      child: Padding(
        padding: const EdgeInsets.only(top: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeIn(child: header),
            if (!live) ...[
              const SizedBox(height: 18),
              InlineBanner(
                message: poll.status == PollStatus.closed
                    ? 'Voting is closed. Results stay hidden from participants until you reveal them.'
                    : 'This poll is no longer accepting votes.',
              ),
            ],
            const SizedBox(height: 32),
            if (timerCard != null) ...[
              FadeIn(delay: const Duration(milliseconds: 80), child: timerCard),
              const SizedBox(height: 24),
            ],
            FadeIn(
              delay: const Duration(milliseconds: 140),
              child: context.isDesktop
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: progress),
                        const SizedBox(width: 24),
                        Expanded(flex: 4, child: options),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [progress, const SizedBox(height: 20), options],
                    ),
            ),
            const SizedBox(height: 32),
            FadeIn(delay: const Duration(milliseconds: 240), child: actions),
            if (live && voted == 0) ...[
              const SizedBox(height: 12),
              Text(
                'Reveal unlocks once the first vote arrives.',
                style: AppText.caption(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
