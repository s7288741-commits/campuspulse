import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models.dart';
import '../../state/actions.dart';
import '../../state/session_providers.dart';
import 'participant_scope.dart';
import '../../core/utils/plural.dart';

/// Participant view of revealed results.
class ParticipantResultsScreen extends ConsumerWidget {
  const ParticipantResultsScreen({super.key, required this.pollId});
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
      builder: (context, room, me) => _Results(room: room, poll: poll, me: me),
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({required this.room, required this.poll, required this.me});
  final Room room;
  final Poll poll;
  final Participant? me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(submittedVotesProvider)[poll.id];
    // Results stay hidden until the host reveals them, even after voting
    // has closed.
    final hidden = poll.status != PollStatus.revealed;
    final revealed = poll.status == PollStatus.revealed;

    // Results are only shown once the host reveals them.
    if (hidden) {
      return ParticipantFrame(
        room: room,
        me: me,
        child: Padding(
          padding: const EdgeInsets.only(top: 48),
          child: Column(
            children: [
              const InlineBanner(
                message: 'The host has not revealed this poll yet.',
                icon: Icons.hourglass_empty_rounded,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: mine == null ? 'Go vote' : 'Back',
                onPressed: () => context.go(
                  mine == null
                      ? AppRoutes.participantPoll(poll.id)
                      : AppRoutes.participantSubmitted(poll.id),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final myOption = poll.options.where((o) => o.id == mine).firstOrNull;
    final agree = myOption != null && poll.leaders.any((o) => o.id == mine);

    return ParticipantFrame(
      room: room,
      me: me,
      child: Padding(
        padding: const EdgeInsets.only(top: 32, bottom: 48),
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
            Text(poll.question, style: AppText.headlineSm(context)),
            if (me != null) ...[
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: MyStandingChip(roomId: room.id, participantId: me!.id),
              ),
            ],
            const SizedBox(height: 22),
            GlassCard(
              highlight: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    poll.leaders.length > 1 ? 'IT\'S A TIE' : 'THE ROOM CHOSE',
                    style: AppText.label(color: AppColors.accent, size: 11),
                  ),
                  const SizedBox(height: 8),
                  CelebrationBurst(
                    radius: 150,
                    child: Text(resultHeadline(poll), style: AppText.serif(30)),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    myOption == null
                        ? 'You didn\'t vote on this one.'
                        : agree
                        ? 'You voted ${myOption.label}, with the room.'
                        : 'You voted ${myOption.label}.',
                    style: AppText.body(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (poll.totalVotes > 0)
              GlassCard(
                padding: const EdgeInsets.fromLTRB(12, 24, 16, 12),
                child: ResultsBarChart(poll: poll, height: 200),
              ),
            const SizedBox(height: 20),
            GlassCard(
              child: ResultsRows(poll: poll, myOptionId: mine),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                ParticipationDonut(poll: poll, size: 84),
                const SizedBox(width: 18),
                Expanded(
                  child: Text(
                    '${plural(poll.totalVotes, 'person', 'people')} voted',
                    style: AppText.body(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: 'Back to waiting room',
              expand: true,
              onPressed: () =>
                  context.go(AppRoutes.participantWaiting(room.id)),
            ),
            const SizedBox(height: 24),
            DemoControls(
              children: [
                SecondaryButton(
                  label: 'Launch next poll',
                  compact: true,
                  icon: Icons.bolt_rounded,
                  onPressed: revealed || poll.status == PollStatus.closed
                      ? () {
                          launchPoll(
                            ref,
                            roomId: room.id,
                            question: MockData.nextQuestion,
                            options: MockData.nextOptions,
                          );
                          context.go(AppRoutes.participantWaiting(room.id));
                        }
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
