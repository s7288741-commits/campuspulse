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

class WaitingScreen extends StatelessWidget {
  const WaitingScreen({super.key, required this.roomId});
  final String roomId;

  @override
  Widget build(BuildContext context) => ParticipantScope(
    roomId: roomId,
    builder: (context, room, me) => _Waiting(room: room, me: me),
  );
}

class _Waiting extends ConsumerStatefulWidget {
  const _Waiting({required this.room, required this.me});
  final Room room;
  final Participant? me;

  @override
  ConsumerState<_Waiting> createState() => _WaitingState();
}

class _WaitingState extends ConsumerState<_Waiting> {
  bool _navigated = false;

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final count = ref.watch(roomParticipantCountProvider(room.id));
    final votes = ref.watch(submittedVotesProvider);
    final myIndex = ref
        .watch(participantsProvider)
        .where((p) => p.roomId == room.id)
        .toList()
        .indexWhere((p) => p.id == widget.me?.id);

    // A poll going live moves everyone straight into it.
    final live = ref
        .watch(pollsProvider)
        .where((p) => p.roomId == room.id && p.status == PollStatus.live)
        .firstOrNull;
    if (live != null && !_navigated) {
      _navigated = true;
      final target = votes.containsKey(live.id)
          ? AppRoutes.participantSubmitted(live.id)
          : AppRoutes.participantPoll(live.id);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(target);
      });
    }

    return ParticipantFrame(
      room: room,
      me: widget.me,
      child: Padding(
        padding: const EdgeInsets.only(top: 36),
        child: Column(
          children: [
            ParticipantTabs(roomId: room.id, current: 'room'),
            const SizedBox(height: 28),
            FadeIn(
              child: RoomConstellation(
                total: count,
                youIndex: myIndex < 0 ? null : myIndex,
                height: 230,
              ),
            ),
            const SizedBox(height: 32),
            FadeIn(
              delay: const Duration(milliseconds: 100),
              child: Text(
                'YOU\u2019RE IN',
                style: AppText.label(color: AppColors.accent, spacing: 4),
              ),
            ),
            const SizedBox(height: 14),
            FadeIn(
              delay: const Duration(milliseconds: 180),
              child: Text(
                room.name,
                textAlign: TextAlign.center,
                style: AppText.headlineSm(context),
              ),
            ),
            const SizedBox(height: 22),
            FadeIn(
              delay: const Duration(milliseconds: 260),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AvatarBadge(name: widget.me?.nickname ?? '?', size: 34),
                  const SizedBox(width: 12),
                  Text(
                    widget.me?.nickname ?? 'Guest',
                    style: AppText.sans(
                      16,
                      color: AppColors.text,
                      weight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.me != null) ...[
              const SizedBox(height: 14),
              FadeIn(
                delay: const Duration(milliseconds: 300),
                child: MyStandingChip(
                  roomId: room.id,
                  participantId: widget.me!.id,
                ),
              ),
            ],
            const SizedBox(height: 28),
            FadeIn(
              delay: const Duration(milliseconds: 340),
              child: Text(
                'Waiting for the host to start an activity.\nThis page updates on its own.',
                textAlign: TextAlign.center,
                style: AppText.body(),
              ),
            ),
            const SizedBox(height: 22),
            FadeIn(
              delay: const Duration(milliseconds: 400),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StatusPill.room(room.status),
                  const SizedBox(width: 12),
                  const Icon(
                    Icons.group_outlined,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Text('$count in the room', style: AppText.caption()),
                ],
              ),
            ),
            const SizedBox(height: 48),
            DemoControls(
              children: [
                SecondaryButton(
                  label: 'Launch a poll',
                  icon: Icons.bolt_rounded,
                  compact: true,
                  onPressed: () => launchPoll(
                    ref,
                    roomId: room.id,
                    question: MockData.templateQuestion,
                    options: MockData.templateOptions,
                  ),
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
