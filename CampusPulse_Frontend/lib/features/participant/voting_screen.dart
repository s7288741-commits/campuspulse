import '../../core/config/app_config.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/validation/validators.dart';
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
      pollId: poll.id,
      // Keyed: moving from one poll to the next must start a fresh form.
      builder: (context, room, me) =>
          _Voting(key: ValueKey(poll.id), room: room, poll: poll, me: me),
    );
  }
}

class _Voting extends ConsumerStatefulWidget {
  const _Voting({
    super.key,
    required this.room,
    required this.poll,
    required this.me,
  });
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

  /// multiChoice: the options picked so far.
  final Set<String> _picked = {};

  /// wordCloud: the answer being typed.
  final TextEditingController _word = TextEditingController();

  @override
  void dispose() {
    _word.dispose();
    super.dispose();
  }

  /// Sends the answer for a multiChoice or wordCloud poll (live only).
  Future<VoteResult?> _submitOther() async {
    final poll = widget.poll;
    if (poll.kind == PollKind.multiChoice) {
      if (_picked.isEmpty) {
        setState(() => _error = 'Pick at least one answer.');
        return null;
      }
      final ordered = [
        for (final o in poll.options)
          if (_picked.contains(o.id)) o.id,
      ];
      setState(() {
        _error = null;
        _loading = true;
      });
      return ref.read(liveSessionProvider).submitChoices(poll, ordered);
    }
    final error = Validators.wordAnswer(_word.text);
    if (error != null) {
      setState(() => _error = error);
      return null;
    }
    setState(() {
      _error = null;
      _loading = true;
    });
    return ref.read(liveSessionProvider).submitText(poll, _word.text);
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) ref.read(selectedOptionProvider.notifier).set(null);
    });
  }

  Future<void> _submit() async {
    if (_loading) return;
    final kind = widget.poll.kind;
    if (kind == PollKind.multiChoice || kind == PollKind.wordCloud) {
      final VoteResult? result;
      try {
        result = await _submitOther();
      } on LiveError catch (e) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _error = e.message;
        });
        return;
      }
      if (result == null || !mounted) return;
      return _after(result);
    }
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
    _after(result);
  }

  void _after(VoteResult result) {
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

    // Revealed before this person answered: they see the results like
    // everyone else.
    if (poll.status == PollStatus.revealed && !alreadyVoted && !_redirected) {
      _redirected = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(AppRoutes.participantResults(poll.id));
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
            if (poll.kind == PollKind.multiChoice)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text('Pick all that apply.', style: AppText.caption()),
              ),
            if (poll.kind == PollKind.wordCloud)
              GTextField(
                label: 'Your answer',
                hint: 'A word or a short phrase',
                controller: _word,
                maxLength: Validators.wordMaxLength,
                autofocus: true,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) {
                  if (!(poll.timer?.isPaused ?? false)) _submit();
                },
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
              )
            else if (poll.kind == PollKind.rating)
              _ScalePicker(
                poll: poll,
                selected: selected,
                onPick: _loading
                    ? null
                    : (id) {
                        ref.read(selectedOptionProvider.notifier).set(id);
                        if (_error != null) setState(() => _error = null);
                      },
              )
            else
              for (var i = 0; i < poll.options.length; i++)
                FadeIn(
                  delay: Duration(milliseconds: 180 + i * 70),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: PollOptionCard(
                      index: i,
                      label: poll.options[i].label,
                      selected: poll.kind == PollKind.multiChoice
                          ? _picked.contains(poll.options[i].id)
                          : selected == poll.options[i].id,
                      onTap: _loading
                          ? null
                          : () {
                              final id = poll.options[i].id;
                              if (poll.kind == PollKind.multiChoice) {
                                setState(() {
                                  if (!_picked.remove(id)) _picked.add(id);
                                });
                              } else {
                                ref
                                    .read(selectedOptionProvider.notifier)
                                    .set(id);
                              }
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
              label: poll.kind == PollKind.wordCloud
                  ? 'Submit answer'
                  : 'Submit vote',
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

/// A rating scale: one compact button per number, low to high.
class _ScalePicker extends StatelessWidget {
  const _ScalePicker({
    required this.poll,
    required this.selected,
    required this.onPick,
  });
  final Poll poll;
  final String? selected;
  final ValueChanged<String>? onPick;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            for (final o in poll.options)
              Semantics(
                button: true,
                selected: selected == o.id,
                label: 'Rate ${o.label}',
                onTap: onPick == null ? null : () => onPick!(o.id),
                child: ExcludeSemantics(
                  child: ChoiceChip(
                    label: Text(o.label, style: AppText.serif(20)),
                    selected: selected == o.id,
                    showCheckmark: false,
                    selectedColor: AppColors.accent.withValues(alpha: 0.28),
                    side: BorderSide(
                      color: selected == o.id
                          ? AppColors.accent
                          : AppColors.line,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    onSelected: onPick == null ? null : (_) => onPick!(o.id),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Lowest', style: AppText.caption()),
            Text('Highest', style: AppText.caption()),
          ],
        ),
      ],
    );
  }
}
