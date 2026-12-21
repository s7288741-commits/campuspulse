import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../state/session_providers.dart';
import 'participant_scope.dart';
import '../../core/utils/plural.dart';

class CompletedScreen extends StatelessWidget {
  const CompletedScreen({super.key, required this.roomId});
  final String roomId;

  @override
  Widget build(BuildContext context) => ParticipantScope(
    roomId: roomId,
    redirectIfEnded: false,
    builder: (context, room, me) => _Completed(room: room, me: me),
  );
}

class _Completed extends ConsumerWidget {
  const _Completed({required this.room, required this.me});
  final Room room;
  final Participant? me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final polls = ref
        .watch(pollsProvider)
        .where(
          (p) =>
              p.roomId == room.id &&
              p.status != PollStatus.draft &&
              (me == null || p.createdAt.isAfter(me!.joinedAt)),
        )
        .toList();
    final votes = ref.watch(submittedVotesProvider);
    final count = ref.watch(roomParticipantCountProvider(room.id));
    final answered = polls.where((p) => votes.containsKey(p.id)).length;

    // Reached while the room is still running (e.g. a stale link).
    if (room.status != RoomStatus.ended) {
      return ParticipantFrame(
        room: room,
        me: me,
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
      me: me,
      canLeave: false,
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeIn(
              child: Row(
                children: [
                  const StatusPill(
                    kind: PillKind.ended,
                    label: 'Room completed',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FadeIn(
              delay: const Duration(milliseconds: 100),
              child: Text(
                'Thanks for taking part.',
                style: AppText.headlineSm(context),
              ),
            ),
            const SizedBox(height: 14),
            FadeIn(
              delay: const Duration(milliseconds: 180),
              child: Text(
                '${room.name} has ended. ${plural(count, 'person', 'people')} shared their voice, '
                'and you answered $answered of ${plural(polls.length, 'poll')}.',
                style: AppText.lead(context),
              ),
            ),
            if (me != null) ...[
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerLeft,
                child: MyStandingChip(roomId: room.id, participantId: me!.id),
              ),
            ],
            if (polls.isNotEmpty) ...[
              const SizedBox(height: 32),
              const SectionHeader('Your answers'),
              for (final p in polls.take(5))
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.question, style: AppText.serif(21, height: 1.2)),
                        const SizedBox(height: 10),
                        Text(
                          switch (votes[p.id]) {
                            final id? =>
                              'You: ${p.options.where((o) => o.id == id).firstOrNull?.label ?? '\u2014'}',
                            null => 'You didn\u2019t vote on this one',
                          },
                          style: AppText.sans(
                            13.5,
                            color: votes.containsKey(p.id)
                                ? AppColors.accentLight
                                : AppColors.textMuted,
                          ),
                        ),
                        if (p.leading != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Room\u2019s top answer: ${p.leading!.label}',
                            style: AppText.caption(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 28),
            SecondaryButton(
              label: 'See the final leaderboard',
              icon: Icons.emoji_events_outlined,
              expand: true,
              onPressed: () =>
                  context.go(AppRoutes.participantLeaderboard(room.id)),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Return home',
              icon: Icons.home_outlined,
              expand: true,
              onPressed: () => context.go(AppRoutes.landing),
            ),
          ],
        ),
      ),
    );
  }
}
