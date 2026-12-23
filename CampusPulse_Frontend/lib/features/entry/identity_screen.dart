import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:campuspulse_client/campuspulse_client.dart' as api;

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/validation/validators.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../state/live_session.dart';
import '../../state/session_providers.dart';

class IdentityScreen extends ConsumerStatefulWidget {
  const IdentityScreen({super.key});

  @override
  ConsumerState<IdentityScreen> createState() => _IdentityScreenState();
}

class _IdentityScreenState extends ConsumerState<IdentityScreen> {
  final _nickname = TextEditingController();
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _nickname.dispose();
    super.dispose();
  }

  Future<void> _join(Room room) async {
    if (_loading) return;
    var error = Validators.nickname(_nickname.text);
    final taken = ref
        .read(participantsForRoomProvider(room.id))
        .any(
          (p) =>
              p.nickname.toLowerCase() ==
              Validators.normalize(_nickname.text).toLowerCase(),
        );
    if (error == null && taken) {
      error = 'Someone is already using that nickname.';
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() {
      _error = null;
      _loading = true;
    });
    if (AppConfig.isLive) return _joinLive(room);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    // The room may have ended while the request was in flight.
    final current = ref.read(roomsProvider.notifier).byId(room.id);
    if (current == null || current.status == RoomStatus.ended) {
      setState(() => _loading = false);
      ref.read(pendingRoomCodeProvider.notifier).set(null);
      context.go(AppRoutes.join);
      return;
    }
    final nick = Validators.normalize(_nickname.text);
    final me = ref.read(participantsProvider.notifier).add(room.id, nick);
    ref.read(currentParticipantIdProvider.notifier).set(me.id);
    ref.read(nicknameProvider.notifier).set(nick);
    ref.read(currentRoomIdProvider.notifier).set(room.id);
    ref.read(roleProvider.notifier).set(UserRole.participant);
    context.go(AppRoutes.participantWaiting(room.id));
  }

  /// Live mode: the server checks the nickname and the room, and returns
  /// this device's participant token (kept on the device only).
  Future<void> _joinLive(Room room) async {
    try {
      final roomId = await ref
          .read(liveSessionProvider)
          .joinRoom(room.code, _nickname.text);
      if (!mounted) return;
      context.go(AppRoutes.participantWaiting(roomId));
    } on LiveError catch (e) {
      if (!mounted) return;
      if (e.code == api.CampusPulseErrorCode.roomEnded) {
        // The page then shows "This room has ended".
        ref.read(roomsProvider.notifier).setStatus(room.id, RoomStatus.ended);
      }
      setState(() {
        _loading = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = ref.watch(pendingRoomCodeProvider);
    final rooms = ref.watch(roomsProvider);
    final room = code == null
        ? null
        : rooms.where((r) => r.code == code).firstOrNull;

    if (room == null || room.status == RoomStatus.ended) {
      return PageFrame(
        child: FeedbackPanel(
          room == null ? FeedbackCase.roomNotFound : FeedbackCase.roomEnded,
          actions: [
            PrimaryButton(
              label: 'Try another code',
              onPressed: () => context.go(AppRoutes.join),
            ),
          ],
        ),
      );
    }

    return PageFrame(
      showBack: true,
      onBack: () => context.go(AppRoutes.join),
      maxWidth: 560,
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeIn(
              child: Text(
                'YOU\u2019RE JOINING',
                style: AppText.label(color: AppColors.accent, spacing: 4),
              ),
            ),
            const SizedBox(height: 16),
            FadeIn(
              delay: const Duration(milliseconds: 80),
              child: Text(room.name, style: AppText.headline(context)),
            ),
            const SizedBox(height: 16),
            FadeIn(
              delay: const Duration(milliseconds: 160),
              child: Row(
                children: [
                  StatusPill.room(room.status),
                  const SizedBox(width: 14),
                  Text(room.code, style: AppText.code(14, spacing: 4)),
                ],
              ),
            ),
            const SizedBox(height: 36),
            FadeIn(
              delay: const Duration(milliseconds: 240),
              child: GlassCard(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GTextField(
                      label: 'Your nickname',
                      hint: 'e.g. Maya',
                      controller: _nickname,
                      autofocus: true,
                      maxLength: 20,
                      prefixIcon: Icons.person_outline_rounded,
                      textInputAction: TextInputAction.go,
                      helperText:
                          'Others in the room will see this name. The host '
                          'can see it next to your answers and export both.',
                      errorText: _error,
                      onChanged: (_) {
                        if (_error != null) setState(() => _error = null);
                      },
                      onSubmitted: (_) => _join(room),
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'Join room',
                      expand: true,
                      loading: _loading,
                      onPressed: () => _join(room),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
