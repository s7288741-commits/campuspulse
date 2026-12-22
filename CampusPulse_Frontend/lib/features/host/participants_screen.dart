import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/widgets/live_feedback.dart';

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
                if (AppConfig.isLive && room.status != RoomStatus.ended) ...[
                  const SizedBox(height: 18),
                  _LockSwitch(room: room),
                ],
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
                                trailing:
                                    AppConfig.isLive &&
                                        room.status != RoomStatus.ended
                                    ? IconButton(
                                        tooltip: 'Remove ${people[i].nickname}',
                                        icon: const Icon(
                                          Icons.person_remove_outlined,
                                        ),
                                        color: AppColors.textMuted,
                                        onPressed: () =>
                                            _remove(context, ref, people[i]),
                                      )
                                    : null,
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

Future<void> _remove(
  BuildContext context,
  WidgetRef ref,
  Participant person,
) async {
  final ok = await ConfirmDialogs.removeParticipant(context, person.nickname);
  if (!ok || !context.mounted) return;
  await runLive(
    context,
    ref: ref,
    (live) => live.removeParticipant(person.roomId, person.id),
  );
}

/// Host switch: a locked room refuses new joins (checked by the server).
class _LockSwitch extends ConsumerStatefulWidget {
  const _LockSwitch({required this.room});
  final Room room;

  @override
  ConsumerState<_LockSwitch> createState() => _LockSwitchState();
}

class _LockSwitchState extends ConsumerState<_LockSwitch> {
  bool _busy = false;

  Future<void> _toggle(bool locked) async {
    setState(() => _busy = true);
    await runLive(
      context,
      ref: ref,
      (live) => live.setRoomLock(widget.room.id, locked: locked),
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final locked = widget.room.locked;
    final status = locked
        ? 'Room locked: no one new can join'
        : 'Room open: anyone with the code can join';
    // One switch for assistive technology: the label, the state, what it
    // means, and the action, all on the same node.
    return Semantics(
      label: 'Lock room',
      value: status,
      toggled: locked,
      enabled: !_busy,
      onTap: _busy ? null : () => _toggle(!locked),
      excludeSemantics: true,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            Icon(
              locked ? Icons.lock_rounded : Icons.lock_open_rounded,
              color: locked ? AppColors.accent : AppColors.textMuted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                status,
                style: AppText.sans(14.5, color: AppColors.text),
              ),
            ),
            Switch(value: locked, onChanged: _busy ? null : _toggle),
          ],
        ),
      ),
    );
  }
}
