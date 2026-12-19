import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../state/session_providers.dart';
import 'host_room_scope.dart';

class ParticipantsScreen extends ConsumerWidget {
  const ParticipantsScreen({super.key, required this.roomId});
  final String roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return HostRoomScope(
      roomId: roomId,
      builder: (context, room) {
        final people = ref.watch(participantsForRoomProvider(room.id));
        final count = ref.watch(roomParticipantCountProvider(room.id));
        final hasLivePoll = ref
            .watch(pollsProvider)
            .any((p) => p.roomId == room.id && p.status == PollStatus.live);

        return PageFrame(
          section: AppSection.host,
          roomId: room.id,
          showBack: true,
          onBack: () => context.go(AppRoutes.hostRoom(room.id)),
          maxWidth: 820,
          child: Padding(
            padding: const EdgeInsets.only(top: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PARTICIPANTS',
                  style: AppText.label(color: AppColors.accent, spacing: 4),
                ),
                const SizedBox(height: 16),
                Text('$count in the room', style: AppText.headline(context)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 14,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusPill.room(room.status),
                    Text(
                      room.name,
                      style: AppText.sans(14, color: AppColors.text),
                    ),
                    Text(room.code, style: AppText.code(13, spacing: 3.6)),
                  ],
                ),
                const SizedBox(height: 24),
                HostRoomTabs(roomId: room.id, current: 'participants'),
                const SizedBox(height: 28),
                GlassCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  child: people.isEmpty
                      ? const FeedbackPanel(FeedbackCase.noParticipants)
                      : Column(
                          children: [
                            for (var i = 0; i < people.length; i++) ...[
                              ParticipantTile(
                                participant: people[i],
                                showVoteState: hasLivePoll,
                              ),
                              if (i != people.length - 1)
                                Divider(height: 1, color: AppColors.line),
                            ],
                          ],
                        ),
                ),
                const SizedBox(height: 28),
                PrimaryButton(
                  label: 'Back to room',
                  icon: Icons.arrow_back_rounded,
                  onPressed: () => context.go(AppRoutes.hostRoom(room.id)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
