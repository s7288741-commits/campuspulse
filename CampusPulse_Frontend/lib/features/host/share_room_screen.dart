import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/responsive.dart';
import '../../core/utils/room_links.dart';
import '../../core/widgets/live_feedback.dart';
import '../../core/widgets/widgets.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models.dart';
import '../../state/actions.dart';
import '../../state/session_providers.dart';
import 'host_room_scope.dart';

class ShareRoomScreen extends StatelessWidget {
  const ShareRoomScreen({super.key, required this.roomId});
  final String roomId;

  @override
  Widget build(BuildContext context) => HostRoomScope(
    roomId: roomId,
    builder: (context, room) => _ShareBody(room: room),
  );
}

class _ShareBody extends ConsumerStatefulWidget {
  const _ShareBody({required this.room});
  final Room room;

  @override
  ConsumerState<_ShareBody> createState() => _ShareBodyState();
}

class _ShareBodyState extends ConsumerState<_ShareBody> {
  Timer? _arrivals;
  Timer? _copiedReset;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    // MOCK: people trickle in so the waiting state feels alive. The real
    // backend will push joins over a stream instead.
    if (AppConfig.isLive) return; // real joins arrive over the stream
    _arrivals = Timer.periodic(const Duration(milliseconds: 2800), (_) {
      if (!mounted) return;
      final joined = ref.read(participantsForRoomProvider(widget.room.id));
      if (joined.length >= 8) {
        _arrivals?.cancel();
        return;
      }
      final taken = joined.map((p) => p.nickname).toSet();
      final next = MockData.arrivals.firstWhere(
        (n) => !taken.contains(n),
        orElse: () => 'Guest${joined.length}',
      );
      ref.read(participantsProvider.notifier).add(widget.room.id, next);
    });
  }

  @override
  void dispose() {
    _arrivals?.cancel();
    _copiedReset?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    if (!await copyOrShow(context, widget.room.code) || !mounted) return;
    setState(() => _copied = true);
    _copiedReset?.cancel();
    _copiedReset = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  void _share() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.navy,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _ShareSheet(room: widget.room),
    );
  }

  void _continue() {
    // Live mode: the server marks the room live when its first poll starts.
    if (!AppConfig.isLive && widget.room.status == RoomStatus.waiting) {
      ref
          .read(roomsProvider.notifier)
          .setStatus(widget.room.id, RoomStatus.live);
    }
    context.go(AppRoutes.hostRoom(widget.room.id));
  }

  Future<void> _cancelRoom() async {
    final ok = await ConfirmDialogs.endRoom(context);
    if (!ok || !mounted) return;
    if (AppConfig.isLive) {
      final done = await runLive(
        context,
        (live) => live.endRoom(widget.room.id),
        ref: ref,
      );
      if (!done || !mounted) return;
    } else {
      endRoom(ref, widget.room.id);
    }
    context.go(AppRoutes.hostHome);
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final people = ref.watch(participantsForRoomProvider(room.id));

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeIn(
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.success.withValues(alpha: 0.16),
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.5),
                  ),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'ROOM CREATED',
                style: AppText.label(color: AppColors.success, spacing: 3.6),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FadeIn(
          delay: const Duration(milliseconds: 80),
          child: Text(room.name, style: AppText.headline(context)),
        ),
        const SizedBox(height: 14),
        FadeIn(
          delay: const Duration(milliseconds: 160),
          child: Text(
            'Share this code or let people scan the QR.',
            style: AppText.lead(context),
          ),
        ),
        const SizedBox(height: 32),
        FadeIn(
          delay: const Duration(milliseconds: 240),
          child: RoomCodeDisplay(code: room.code, compact: context.isMobile),
        ),
        const SizedBox(height: 28),
        FadeIn(
          delay: const Duration(milliseconds: 320),
          child: Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              SecondaryButton(
                label: _copied ? 'Copied' : 'Copy code',
                icon: _copied ? Icons.check_rounded : Icons.copy_rounded,
                onPressed: _copy,
              ),
              PrimaryButton(
                label: 'Share invitation',
                icon: Icons.ios_share_rounded,
                onPressed: _share,
              ),
            ],
          ),
        ),
        const SizedBox(height: 36),
        FadeIn(
          delay: const Duration(milliseconds: 400),
          child: GlassCard(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const StatusPill(
                      kind: PillKind.waiting,
                      label: 'Waiting for participants',
                    ),
                    const Spacer(),
                    Text(
                      '${people.length} joined',
                      style: AppText.sans(
                        14,
                        color: AppColors.text,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (people.isEmpty)
                  Text(
                    'Nobody yet. People appear here the moment they join.',
                    style: AppText.caption(),
                  )
                else
                  Wrap(
                    spacing: -8,
                    children: [
                      for (final p in people.reversed.take(8))
                        AvatarBadge(name: p.nickname, size: 38),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 14,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            PrimaryButton(label: 'Continue to dashboard', onPressed: _continue),
            GhostButton(label: 'Cancel room', onPressed: _cancelRoom),
          ],
        ),
      ],
    );

    final qr = FadeIn(
      delay: const Duration(milliseconds: 300),
      child: Column(
        children: [
          QrPanel(
            data: RoomLinks.joinLink(room.code),
            size: context.responsive(mobile: 220.0, desktop: 300.0),
          ),
          const SizedBox(height: 18),
          Text(
            'SCAN TO JOIN',
            style: AppText.label(
              size: 12,
              color: AppColors.textMuted,
              spacing: 3.4,
            ),
          ),
        ],
      ),
    );

    return PageFrame(
      section: AppSection.host,
      roomId: room.id,
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: context.isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: info),
                  const SizedBox(width: 72),
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: qr,
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  info,
                  const SizedBox(height: 48),
                  Center(child: qr),
                ],
              ),
      ),
    );
  }
}

/// Fallback share UI: native share isn't available without an extra plugin,
/// so the invitation is offered as copyable text.
class _ShareSheet extends StatefulWidget {
  const _ShareSheet({required this.room});
  final Room room;

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  bool _copied = false;

  @override
  Widget build(BuildContext context) {
    final text = RoomLinks.inviteText(widget.room);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        28,
        4,
        28,
        28 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Share invitation', style: AppText.serif(32)),
          const SizedBox(height: 8),
          Text(
            'Paste this into a chat, email or slide.',
            style: AppText.body(),
          ),
          const SizedBox(height: 20),
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: SelectableText(
              text,
              style: AppText.sans(14.5, color: AppColors.text, height: 1.6),
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              PrimaryButton(
                label: _copied ? 'Copied' : 'Copy invitation',
                icon: _copied ? Icons.check_rounded : Icons.copy_rounded,
                onPressed: () async {
                  final copied = await copyOrShow(context, text);
                  if (copied && mounted) setState(() => _copied = true);
                },
              ),
              GhostButton(
                label: 'Close',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
