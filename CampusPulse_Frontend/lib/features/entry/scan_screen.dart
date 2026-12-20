import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/room_links.dart';
import '../../core/widgets/widgets.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models.dart';
import '../../state/live_session.dart';
import '../../state/session_providers.dart';

enum _ScanState { scanning, denied, identified, invalid }

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  MobileScannerController? _controller;
  _ScanState _state = _ScanState.scanning;
  Room? _found;
  bool _handled = false;

  /// The camera plugin supports web, Android and iOS. Elsewhere we show a
  /// stand-in viewfinder and the demo scan button.
  bool get _cameraSupported =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  @override
  void initState() {
    super.initState();
    if (_cameraSupported) {
      _controller = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
      );
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _onCode(String? raw) {
    if (_handled) return;
    final code = RoomLinks.parseCode(raw);
    if (AppConfig.isLive) {
      _onCodeLive(code);
      return;
    }
    final room = code == null
        ? null
        : ref.read(roomsProvider.notifier).byCode(code);
    if (room == null || room.status == RoomStatus.ended) {
      setState(() => _state = _ScanState.invalid);
      return;
    }
    _handled = true;
    ref.read(pendingRoomCodeProvider.notifier).set(room.code);
    setState(() {
      _found = room;
      _state = _ScanState.identified;
    });
    // Let the "room found" moment land before moving on.
    Future<void>.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) context.go(AppRoutes.joinIdentity);
    });
  }

  /// Live mode: the server confirms the room before the nickname step.
  Future<void> _onCodeLive(String? code) async {
    if (code == null) {
      setState(() => _state = _ScanState.invalid);
      return;
    }
    _handled = true; // one lookup at a time
    Room? room;
    try {
      room = await ref.read(liveSessionProvider).previewRoom(code);
    } on LiveError {
      room = null;
    }
    if (!mounted) return;
    if (room == null || room.status == RoomStatus.ended) {
      setState(() {
        _handled = false;
        _state = _ScanState.invalid;
      });
      return;
    }
    ref.read(pendingRoomCodeProvider.notifier).set(room.code);
    setState(() {
      _found = room;
      _state = _ScanState.identified;
    });
    Future<void>.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) context.go(AppRoutes.joinIdentity);
    });
  }

  void _retry() {
    setState(() {
      _state = _ScanState.scanning;
      _handled = false;
    });
    _controller?.start();
  }

  Widget _viewfinder() {
    final controller = _controller;
    final Widget camera = controller == null
        ? const _StandInCamera()
        : MobileScanner(
            controller: controller,
            onDetect: (capture) {
              for (final b in capture.barcodes) {
                if (b.rawValue != null) {
                  _onCode(b.rawValue);
                  break;
                }
              }
            },
            errorBuilder: (context, error) {
              if (error.errorCode == MobileScannerErrorCode.permissionDenied) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted && _state != _ScanState.denied) {
                    setState(() => _state = _ScanState.denied);
                  }
                });
                return const _StandInCamera(denied: true);
              }
              return const _StandInCamera();
            },
          );
    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: [camera, const _ViewfinderOverlay()],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      showBack: true,
      onBack: () => context.go(AppRoutes.join),
      maxWidth: 520,
      child: Padding(
        padding: const EdgeInsets.only(top: 32),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          child: switch (_state) {
            _ScanState.denied => _Denied(
              key: const ValueKey('denied'),
              onRetry: _retry,
              onDemo: AppConfig.isLive
                  ? null
                  : () => _onCode(RoomLinks.joinLink(MockData.sampleRoomCode)),
            ),
            _ScanState.identified => _Identified(
              key: const ValueKey('found'),
              room: _found!,
            ),
            _ => Column(
              key: const ValueKey('scan'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SCAN',
                  style: AppText.label(color: AppColors.accent, spacing: 4),
                ),
                const SizedBox(height: 16),
                Text('Scan to join', style: AppText.headline(context)),
                const SizedBox(height: 12),
                Text(
                  'Point your camera at the QR code on the host\u2019s screen.',
                  style: AppText.lead(context),
                ),
                const SizedBox(height: 28),
                _viewfinder(),
                if (_state == _ScanState.invalid) ...[
                  const SizedBox(height: 16),
                  InlineBanner(
                    tone: FeedbackTone.error,
                    message:
                        '${FeedbackCase.roomNotFound.title}. This code isn\u2019t an open CampusPulse room.',
                  ),
                ],
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    if (!AppConfig.isLive)
                      SecondaryButton(
                        label: 'Demo: simulate a scan',
                        icon: Icons.auto_awesome_rounded,
                        onPressed: () => _onCode(
                          RoomLinks.joinLink(MockData.sampleRoomCode),
                        ),
                      ),
                    GhostButton(
                      label: 'Enter code instead',
                      onPressed: () => context.go(AppRoutes.join),
                    ),
                  ],
                ),
              ],
            ),
          },
        ),
      ),
    );
  }
}

class _Denied extends StatelessWidget {
  const _Denied({super.key, required this.onRetry, required this.onDemo});
  final VoidCallback onRetry;
  final VoidCallback? onDemo;

  @override
  Widget build(BuildContext context) => FeedbackPanel(
    FeedbackCase.cameraDenied,
    actions: [
      PrimaryButton(
        label: 'Enter code instead',
        onPressed: () => context.go(AppRoutes.join),
      ),
      SecondaryButton(label: 'Try again', onPressed: onRetry),
      if (onDemo != null)
        GhostButton(label: 'Demo: simulate a scan', onPressed: onDemo),
    ],
  );
}

class _Identified extends StatelessWidget {
  const _Identified({super.key, required this.room});
  final Room room;

  @override
  Widget build(BuildContext context) => StatusPanel(
    icon: Icons.check_rounded,
    tone: FeedbackTone.success,
    title: 'Room found',
    message: '${room.name} \u00b7 ${room.code}\nTaking you in\u2026',
  );
}

/// Used where no camera is available (desktop) or access was refused.
class _StandInCamera extends StatelessWidget {
  const _StandInCamera({this.denied = false});
  final bool denied;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1B1613), Color(0xFF2D2621)],
      ),
    ),
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              denied ? Icons.no_photography_outlined : Icons.videocam_outlined,
              color: AppColors.textMuted,
              size: 34,
            ),
            const SizedBox(height: 12),
            Text(
              denied ? 'Camera access is off' : 'Camera preview appears here',
              textAlign: TextAlign.center,
              style: AppText.caption(),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Corner brackets and a slow scan line.
class _ViewfinderOverlay extends StatefulWidget {
  const _ViewfinderOverlay();

  @override
  State<_ViewfinderOverlay> createState() => _ViewfinderOverlayState();
}

class _ViewfinderOverlayState extends State<_ViewfinderOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      IgnorePointer(child: CustomPaint(painter: _BracketPainter(_c)));
}

class _BracketPainter extends CustomPainter {
  _BracketPainter(this.t) : super(repaint: t);
  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = size.width * 0.14;
    final rect = Rect.fromLTRB(
      inset,
      inset,
      size.width - inset,
      size.height - inset,
    );
    final len = rect.width * 0.18;
    final p = Paint()
      ..color = AppColors.accentLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    void corner(Offset o, double dx, double dy) {
      canvas.drawLine(o, o + Offset(dx * len, 0), p);
      canvas.drawLine(o, o + Offset(0, dy * len), p);
    }

    corner(rect.topLeft, 1, 1);
    corner(rect.topRight, -1, 1);
    corner(rect.bottomLeft, 1, -1);
    corner(rect.bottomRight, -1, -1);

    final y = rect.top + rect.height * Curves.easeInOut.transform(t.value);
    final line = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          AppColors.accentLight.withValues(alpha: 0.9),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(rect.left, y - 1, rect.width, 2));
    canvas.drawRect(Rect.fromLTWH(rect.left, y - 1, rect.width, 2), line);
  }

  @override
  bool shouldRepaint(_BracketPainter old) => false;
}
