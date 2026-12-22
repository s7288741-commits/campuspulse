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
import '../../data/mock/mock_data.dart';
import '../../data/models.dart';
import '../../state/live_session.dart';
import '../../state/session_providers.dart';

class JoinScreen extends ConsumerStatefulWidget {
  const JoinScreen({super.key, this.linkedCode});

  /// A room code from a QR or invite link: filled in and looked up at once.
  final String? linkedCode;

  @override
  ConsumerState<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends ConsumerState<JoinScreen> {
  final _code = TextEditingController();
  String? _fieldError;
  FeedbackCase? _problem;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    // Coming back from the scanner or identity step keeps the typed code.
    _code.text = ref.read(pendingRoomCodeProvider) ?? '';
    final linked = widget.linkedCode;
    if (linked != null) {
      _code.text = linked;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _continue();
      });
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_loading) return;
    final error = Validators.roomCode(_code.text);
    if (error != null) {
      setState(() {
        _fieldError = error;
        _problem = null;
      });
      return;
    }
    setState(() {
      _fieldError = null;
      _problem = null;
      _loading = true;
    });
    if (AppConfig.isLive) return _continueLive();
    // Stand-in for the network lookup the backend will do.
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    final room = ref.read(roomsProvider.notifier).byCode(_code.text);
    if (room == null) {
      setState(() {
        _loading = false;
        _problem = FeedbackCase.roomNotFound;
      });
      return;
    }
    if (room.status == RoomStatus.ended) {
      setState(() {
        _loading = false;
        _problem = FeedbackCase.roomEnded;
      });
      return;
    }
    ref.read(pendingRoomCodeProvider.notifier).set(room.code);
    setState(() => _loading = false);
    context.go(AppRoutes.joinIdentity);
  }

  /// Live mode: rejoin with a token saved on this device, otherwise look
  /// the room up on the server and ask for a nickname.
  Future<void> _continueLive() async {
    final live = ref.read(liveSessionProvider);
    try {
      final resumed = await live.resume(_code.text);
      if (!mounted) return;
      if (resumed != null) {
        setState(() => _loading = false);
        context.go(AppRoutes.participantWaiting(resumed));
        return;
      }
      final room = await live.previewRoom(_code.text);
      if (!mounted) return;
      if (room.status == RoomStatus.ended) {
        setState(() {
          _loading = false;
          _problem = FeedbackCase.roomEnded;
        });
        return;
      }
      ref.read(pendingRoomCodeProvider.notifier).set(room.code);
      setState(() => _loading = false);
      context.go(AppRoutes.joinIdentity);
    } on LiveError catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (e.code == api.CampusPulseErrorCode.roomNotFound) {
          _problem = FeedbackCase.roomNotFound;
        } else {
          _fieldError = e.message;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      showBack: true,
      onBack: () => context.go(AppRoutes.landing),
      maxWidth: 560,
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeIn(
              child: Text(
                'JOIN',
                style: AppText.label(color: AppColors.accent, spacing: 4),
              ),
            ),
            const SizedBox(height: 18),
            FadeIn(
              delay: const Duration(milliseconds: 80),
              child: Text('Join a room', style: AppText.headline(context)),
            ),
            const SizedBox(height: 14),
            FadeIn(
              delay: const Duration(milliseconds: 160),
              child: Text(
                'Enter the 6-character code from your host\u2019s screen.',
                style: AppText.lead(context),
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
                      label: 'Room code',
                      hint: 'ABC123',
                      large: true,
                      autofocus: true,
                      controller: _code,
                      inputFormatters: GInputFormatters.roomCode,
                      textInputAction: TextInputAction.go,
                      errorText: _fieldError,
                      onChanged: (_) => setState(() {
                        _fieldError = null;
                        _problem = null;
                      }),
                      onSubmitted: (_) => _continue(),
                    ),
                    if (_problem != null) ...[
                      const SizedBox(height: 16),
                      InlineBanner(
                        tone: _problem!.tone,
                        message: '${_problem!.title}. ${_problem!.message}',
                      ),
                    ],
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'Continue',
                      expand: true,
                      loading: _loading,
                      onPressed: _continue,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(child: Divider(color: AppColors.line)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            'OR',
                            style: AppText.label(
                              size: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        Expanded(child: Divider(color: AppColors.line)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SecondaryButton(
                      label: 'Scan QR code',
                      icon: Icons.qr_code_scanner_rounded,
                      expand: true,
                      onPressed: () => context.go(AppRoutes.joinScan),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            FadeIn(
              delay: const Duration(milliseconds: 320),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Where do I find the code? Your host shows it on the big '
                      'screen, next to a QR code you can scan instead.',
                      style: AppText.body(),
                    ),
                  ),
                ],
              ),
            ),
            // The sample room exists only in the local demo data.
            if (!AppConfig.isLive) ...[
              const SizedBox(height: 12),
              GhostButton(
                label: 'Try the demo room \u00b7 ${MockData.sampleRoomCode}',
                onPressed: () => setState(() {
                  _code.text = MockData.sampleRoomCode;
                  _fieldError = null;
                  _problem = null;
                }),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
