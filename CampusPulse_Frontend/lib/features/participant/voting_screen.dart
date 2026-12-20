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
import '../../state/live_session.dart';
import '../../state/session_providers.dart';
import 'participant_scope.dart';

class VotingScreen extends ConsumerWidget {
  const VotingScreen({super.key, required this.pollId});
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
      builder: (context, room, me) => _Voting(room: room, poll: poll, me: me),
    );
  }
}

class _Voting extends ConsumerStatefulWidget {
  const _Voting({required this.room, required this.poll, required this.me});
  final Room room;
  final Poll poll;
  final Participant? me;

  @override
  ConsumerState<_Voting> createState() => _VotingState();
}

class _VotingState extends ConsumerState<_Voting> {
  String? _error;
  bool _loading = false;
  bool _redirected = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) ref.read(selectedOptionProvider.notifier).set(null);
    });
  }

  Future<void> _submit() async {
    if (_loading) return;
    final selected = ref.read(selectedOptionProvider);
    if (selected == null || !widget.poll.options.any((o) => o.id == selected)) {
      setState(() => _error = 'Choose an answer before you submit.');
      return;
    }
    setState(() {
      _error = null;
      _loading = true;
    });
    final VoteResult result;
    if (AppConfig.isLive) {
      try {
        result = await ref
            .read(liveSessionProvider)
            .submitVote(widget.poll, selected);
      } on LiveError catch (e) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _error = e.message;
        });
        return;
      }
      if (!mounted) return;
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 550));
      if (!mounted) return;
      result = submitVote(
        ref,
        poll: widget.poll,
        optionId: selected,
        participantId: widget.me?.id,
      );
    }
    if (result == VoteResult.alreadyVoted) {
      context.go(AppRoutes.participantSubmitted(widget.poll.id));
      return;
    }
    if (result != VoteResult.accepted) {
      setState(() {
        _loading = false;
        _error = switch (result) {
          VoteResult.closed =>
            'Voting has closed, so your answer wasn\u2019t counted.',
          VoteResult.paused =>
            'The host paused the timer. You can vote when it resumes.',
          _ => 'That answer isn\u2019t available. Pick one from the list.',
        };
      });
      return;
    }
    context.go(AppRoutes.participantSubmitted(widget.poll.id));
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final poll = widget.poll;
    final selected = ref.watch(selectedOptionProvider);
    final alreadyVoted = ref.watch(submittedVotesProvider).containsKey(poll.id);

    // One vote per poll: go straight to the confirmation.
    if (alreadyVoted && !_redirected) {
      _redirected = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(AppRoutes.participantSubmitted(poll.id));
      });
    }

    if (poll.status != PollStatus.live && poll.timer != null) {
      // Time ran out (or the host ended voting early) before this person voted.
      return ParticipantFrame(
        room: room,
        me: widget.me,
        child: Padding(
          padding: const EdgeInsets.only(top: 40),
          child: Column(
            children: [
              PollCountdown(poll: poll, size: 150),
              const SizedBox(height: 28),
              StatusPanel(
                icon: Icons.timer_off_outlined,
                title: 'Voting has closed',
                message: 'The time for this poll is over. Your answer wasn\u2019t recorded.',
                actions: [
                  PrimaryButton(
                    label: 'Back to waiting room',
                    onPressed: () =>
                        context.go(AppRoutes.participantWaiting(room.id)),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    if (poll.status != PollStatus.live) {
      return ParticipantFrame(
        room: room,
        me: widget.me,
        child: FeedbackPanel(
          FeedbackCase.pollNotActive,
          actions: [
            PrimaryButton(
              label: 'Back to waiting room',
              onPressed: () =>
                  context.go(AppRoutes.participantWaiting(room.id)),
            ),
          ],
        ),
      );
    }

    return ParticipantFrame(
      room: room,
      me: widget.me,
      child: Padding(
        padding: const EdgeInsets.only(top: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeIn(
              child: Row(
                children: [
                  StatusPill.poll(poll.status),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      room.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption(),
                    ),
                  ),
                ],
              ),
            ),
            if (poll.timer != null) ...[
              const SizedBox(height: 22),
              Center(child: PollCountdown(poll: poll, size: 132)),
            ],
            const SizedBox(height: 22),
            FadeIn(
              delay: const Duration(milliseconds: 100),
              child: Text(poll.question, style: AppText.headlineSm(context)),
            ),
            const SizedBox(height: 28),
            for (var i = 0; i < poll.options.length; i++)
              FadeIn(
                delay: Duration(milliseconds: 180 + i * 70),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: PollOptionCard(
                    index: i,
                    label: poll.options[i].label,
                    selected: selected == poll.options[i].id,
                    onTap: _loading
                        ? null
                        : () {
                            ref
                                .read(selectedOptionProvider.notifier)
                                .set(poll.options[i].id);
                            if (_error != null) setState(() => _error = null);
                          },
                  ),
                ),
              ),
            if (_error != null) ...[
              const SizedBox(height: 4),
              InlineBanner(message: _error!, tone: FeedbackTone.error),
            ],
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Submit vote',
              expand: true,
              loading: _loading,
              onPressed: (poll.timer?.isPaused ?? false) ? null : _submit,
            ),
            const SizedBox(height: 14),
            Center(
              child: Text(
                'Results appear when the host reveals them.',
                style: AppText.caption(
                  color: AppColors.textMuted.withValues(alpha: 0.8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
