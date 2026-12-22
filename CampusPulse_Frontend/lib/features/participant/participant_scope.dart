import '../../core/config/app_config.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../state/live_session.dart';
import '../../state/session_providers.dart';

/// Shared frame for participant screens: resolves the room and this
/// device's participant, sends people to the completed page when the host
/// ends the room, and supplies the compact top bar.
class ParticipantScope extends ConsumerStatefulWidget {
  const ParticipantScope({
    super.key,
    required this.roomId,
    required this.builder,
    this.redirectIfEnded = true,
  });

  final String roomId;
  final bool redirectIfEnded;
  final Widget Function(BuildContext context, Room room, Participant? me)
  builder;

  @override
  ConsumerState<ParticipantScope> createState() => _ParticipantScopeState();
}

class _ParticipantScopeState extends ConsumerState<ParticipantScope> {
  bool _redirected = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(currentRoomIdProvider.notifier).set(widget.roomId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final room = ref.watch(
      roomsProvider.select((rooms) {
        for (final r in rooms) {
          if (r.id == widget.roomId) return r;
        }
        return null;
      }),
    );
    final meId = ref.watch(currentParticipantIdProvider);
    final me = ref.watch(
      participantsProvider.select((list) {
        for (final p in list) {
          if (p.id == meId) return p;
        }
        return null;
      }),
    );

    if (room == null) {
      return PageFrame(
        section: AppSection.participant,
        maxWidth: 520,
        child: FeedbackPanel(
          FeedbackCase.roomNotFound,
          actions: [
            PrimaryButton(
              label: 'Back to start',
              onPressed: () => context.go(AppRoutes.landing),
            ),
          ],
        ),
      );
    }

    if (ref.watch(removedRoomsProvider).contains(widget.roomId)) {
      return PageFrame(
        section: AppSection.participant,
        maxWidth: 520,
        child: StatusPanel(
          icon: Icons.person_remove_outlined,
          title: 'You were removed from this room',
          message:
              'The host removed you, so you can no longer vote or ask '
              'questions here.',
          actions: [
            PrimaryButton(
              label: 'Join another room',
              onPressed: () => context.go(AppRoutes.join),
            ),
          ],
        ),
      );
    }

    if (ref.watch(expiredRoomsProvider).contains(widget.roomId)) {
      return PageFrame(
        section: AppSection.participant,
        maxWidth: 520,
        child: StatusPanel(
          icon: Icons.key_off_outlined,
          title: 'Your session for this room has ended',
          message:
              'The server no longer recognises this device in the room. '
              'Join again with the room code to keep taking part.',
          actions: [
            PrimaryButton(
              label: 'Join again',
              onPressed: () => context.go(AppRoutes.join),
            ),
          ],
        ),
      );
    }

    // Only a participant who joined *this* room may see its screens.
    // After a reload or a leave, the session is gone.
    if (me == null || me.roomId != room.id) {
      return PageFrame(
        section: AppSection.participant,
        maxWidth: 520,
        child: StatusPanel(
          icon: Icons.lock_clock_outlined,
          title: 'Session expired',
          message: 'Join the room again with its code to continue.',
          actions: [
            PrimaryButton(
              label: 'Join a room',
              onPressed: () => context.go(AppRoutes.join),
            ),
          ],
        ),
      );
    }

    if (widget.redirectIfEnded &&
        room.status == RoomStatus.ended &&
        !_redirected) {
      _redirected = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(AppRoutes.participantCompleted(room.id));
      });
    }

    return widget.builder(context, room, me);
  }
}

/// Leave flow: confirm, drop out of the room, return to the landing page.
Future<void> leaveRoom(
  BuildContext context,
  WidgetRef ref,
  Participant? me,
) async {
  final ok = await ConfirmDialogs.leaveRoom(context);
  if (!ok || !context.mounted) return;
  if (AppConfig.isLive) {
    // Forget the room on this device; the server keeps its history.
    if (me != null) await ref.read(liveSessionProvider).leave(me.roomId);
    ref.read(currentRoomIdProvider.notifier).set(null);
  } else if (me != null) {
    ref.read(participantsProvider.notifier).remove(me.id);
  }
  if (!context.mounted) return;
  ref.read(currentParticipantIdProvider.notifier).set(null);
  ref.read(nicknameProvider.notifier).set(null);
  context.go(AppRoutes.landing);
}

/// Frame used by every participant screen.
class ParticipantFrame extends ConsumerWidget {
  const ParticipantFrame({
    super.key,
    required this.room,
    required this.me,
    required this.child,
    this.canLeave = true,
  });

  final Room room;
  final Participant? me;
  final Widget child;
  final bool canLeave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PageFrame(
      section: AppSection.participant,
      maxWidth: 520,
      topBarTrailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: AppColors.line),
              color: Colors.white.withValues(alpha: 0.05),
            ),
            child: Text(room.code, style: AppText.code(12, spacing: 2.6)),
          ),
          if (canLeave)
            IconButton(
              tooltip: 'Leave room',
              onPressed: () => leaveRoom(context, ref, me),
              icon: const Icon(Icons.logout_rounded, size: 20),
              color: AppColors.textMuted,
            ),
        ],
      ),
      child: child,
    );
  }
}
