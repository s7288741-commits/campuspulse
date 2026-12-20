import '../../core/config/app_config.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../state/actions.dart';
import '../../state/session_providers.dart';
import 'participant_scope.dart';

class SubmittedScreen extends ConsumerWidget {
  const SubmittedScreen({super.key, required this.pollId});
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
    if (poll == null) {
      return PageFrame(
        section: AppSection.participant,
        maxWidth: 520,
        child: FeedbackPanel(
          FeedbackCase.pollNotActive,
          actions: [
            PrimaryButton(
              label: 'Back to start',
              onPressed: () => context.go(AppRoutes.landing),
            ),
          ],
        ),
      );
    }
    return ParticipantScope(
      roomId: poll.roomId,
      builder: (context, room, me) =>
          _Submitted(room: room, poll: poll, me: me),
    );
  }
}

class _Submitted extends ConsumerStatefulWidget {
  const _Submitted({required this.room, required this.poll, required this.me});
  final Room room;
  final Poll poll;
  final Participant? me;

  @override
  ConsumerState<_Submitted> createState() => _SubmittedState();
}

class _SubmittedState extends ConsumerState<_Submitted> {
  bool _navigated = false;

  void _later(String path) {
    if (_navigated) return;
    _navigated = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(path);
    });
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final poll = widget.poll;
    final answerId = ref.watch(submittedVotesProvider)[poll.id];
    final people = ref.watch(participantsForRoomProvider(room.id));
    // Live mode: the server sends only a total, never who voted.
    final voted = AppConfig.isLive
        ? poll.totalVotes
        : people.where((p) => p.hasVoted).length;

    // No recorded vote (direct visit): send them to vote.
    if (answerId == null) {
      _later(AppRoutes.participantPoll(poll.id));
      return const SizedBox.shrink();
    }
    // Host revealed: results appear.
    if (poll.status == PollStatus.revealed) {
      _later(AppRoutes.participantResults(poll.id));
    }

    final answer = poll.options.where((o) => o.id == answerId).firstOrNull;
    final closed = poll.status == PollStatus.closed;

    return ParticipantFrame(
      room: room,
      me: widget.me,
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Column(
          children: [
            CelebrationBurst(
              radius: 130,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.6, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.elasticOut,
                builder: (context, v, child) =>
                    Transform.scale(scale: v, child: child),
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.success.withValues(alpha: 0.14),
                    border: Border.all(
                      color: AppColors.success.withValues(alpha: 0.55),
                      width: 1.6,
                    ),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: AppColors.success,
                    size: 42,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 26),
            FadeIn(
              child: Text('Vote submitted', style: AppText.headlineSm(context)),
            ),
            const SizedBox(height: 12),
            FadeIn(
              delay: const Duration(milliseconds: 100),
              child: Text(
                poll.question,
                textAlign: TextAlign.center,
                style: AppText.body(),
              ),
            ),
            const SizedBox(height: 28),
            FadeIn(
              delay: const Duration(milliseconds: 200),
              child: GlassCard(
                highlight: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'YOUR ANSWER',
                            style: AppText.label(
                              size: 11,
                              color: AppColors.textMuted,
                              spacing: 2.6,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            answer?.label ?? '',
                            style: AppText.serif(30, height: 1.1),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
            if (widget.me != null) ...[
              const SizedBox(height: 18),
              MyStandingChip(roomId: room.id, participantId: widget.me!.id),
            ],
            const SizedBox(height: 30),
            if (poll.timer != null) ...[
              PollCountdown(poll: poll, size: 120),
              const SizedBox(height: 28),
            ],
            if (closed) ...[
              const InlineBanner(
                message: 'Voting has closed. Your answer is counted, and results appear when the host reveals them.',
                icon: Icons.lock_clock_outlined,
              ),
              const SizedBox(height: 24),
            ],
            ...[
              const WaitingPulse(size: 96),
              const SizedBox(height: 20),
              Text(
                'Waiting for the host to reveal results',
                textAlign: TextAlign.center,
                style: AppText.sans(
                  15,
                  color: AppColors.text,
                  weight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$voted of ${people.length} have voted',
                style: AppText.caption(),
              ),
            ],
            const SizedBox(height: 44),
            DemoControls(
              children: [
                SecondaryButton(
                  label: 'Reveal results',
                  icon: Icons.visibility_outlined,
                  compact: true,
                  onPressed:
                      poll.status == PollStatus.live ||
                          poll.status == PollStatus.closed
                      ? () => revealResults(ref, poll.id)
                      : null,
                ),
                GhostButton(
                  label: 'End the room',
                  compact: true,
                  onPressed: () => endRoom(ref, room.id),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
