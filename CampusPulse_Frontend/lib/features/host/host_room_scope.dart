import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/routes.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../state/session_providers.dart';

/// Resolves the room for a host route, records it as the current room, and
/// shows a friendly state when the id is unknown (e.g. after a refresh).
class HostRoomScope extends ConsumerStatefulWidget {
  const HostRoomScope({super.key, required this.roomId, required this.builder});

  final String roomId;
  final Widget Function(BuildContext context, Room room) builder;

  @override
  ConsumerState<HostRoomScope> createState() => _HostRoomScopeState();
}

class _HostRoomScopeState extends ConsumerState<HostRoomScope> {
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
    if (room == null) {
      return PageFrame(
        section: AppSection.host,
        child: FeedbackPanel(
          FeedbackCase.roomNotFound,
          actions: [
            PrimaryButton(
              label: 'Back to host home',
              onPressed: () => context.go(AppRoutes.hostHome),
            ),
          ],
        ),
      );
    }
    if (ref.watch(expiredRoomsProvider).contains(widget.roomId)) {
      return PageFrame(
        section: AppSection.host,
        maxWidth: 560,
        child: StatusPanel(
          icon: Icons.key_off_outlined,
          title: 'This device can no longer host this room',
          message:
              'The server did not accept this device\u2019s host key for '
              'the room. Open a room you host from your dashboard, or '
              'create a new one.',
          actions: [
            PrimaryButton(
              label: 'Back to host home',
              onPressed: () => context.go(AppRoutes.hostHome),
            ),
          ],
        ),
      );
    }
    return widget.builder(context, room);
  }
}
