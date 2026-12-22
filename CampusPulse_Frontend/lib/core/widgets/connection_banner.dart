import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../state/session_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Live mode: a strip at the top of every screen while the open room's
/// live connection is down. It waits [grace] first, so a normal page
/// change (which reconnects in well under a second) never flashes it.
class ConnectionBanner extends ConsumerStatefulWidget {
  const ConnectionBanner({
    super.key,
    required this.child,
    this.grace = const Duration(seconds: 2),
  });

  final Widget child;
  final Duration grace;

  @override
  ConsumerState<ConnectionBanner> createState() => _ConnectionBannerState();
}

class _ConnectionBannerState extends ConsumerState<ConnectionBanner> {
  Timer? _timer;
  bool _show = false;

  bool _shouldWatch(WidgetRef ref) {
    final roomId = ref.watch(currentRoomIdProvider);
    if (roomId == null) return false;
    if (ref.watch(liveLinkProvider) == LiveLink.connected) return false;
    // A room that ended, or a credential that ended, is not a connection
    // problem: those screens say so themselves.
    if (ref.watch(removedRoomsProvider).contains(roomId)) return false;
    if (ref.watch(expiredRoomsProvider).contains(roomId)) return false;
    final ended = ref.watch(
      roomsProvider.select(
        (rooms) =>
            rooms.any((r) => r.id == roomId && r.status == RoomStatus.ended),
      ),
    );
    return !ended;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final down = _shouldWatch(ref);
    if (!down) {
      _timer?.cancel();
      _timer = null;
      _show = false;
    } else if (!_show && _timer == null) {
      _timer = Timer(widget.grace, () {
        if (mounted) setState(() => _show = true);
      });
    }
    return Stack(
      children: [
        widget.child,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            ignoring: !_show,
            child: AnimatedSlide(
              offset: _show ? Offset.zero : const Offset(0, -1),
              duration: const Duration(milliseconds: 220),
              child: _show ? const _Strip() : const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }
}

class _Strip extends StatelessWidget {
  const _Strip();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Material(
        color: AppColors.ember,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.night,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Connection lost. Reconnecting\u2026 Anything you already sent is saved.',
                    style: AppText.sans(
                      13.5,
                      color: AppColors.night,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
