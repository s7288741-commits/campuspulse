import 'package:campuspulse_client/campuspulse_client.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/routes.dart';
import '../../core/widgets/widgets.dart';
import '../../state/live_session.dart';

/// Shown for a moment after a page reload inside a room: signs this tab
/// back in with its saved key and returns to the screen it was on.
class ResumeScreen extends ConsumerStatefulWidget {
  const ResumeScreen({super.key, required this.to});

  /// The host or participant path that was reloaded.
  final String to;

  @override
  ConsumerState<ResumeScreen> createState() => _ResumeScreenState();
}

class _ResumeScreenState extends ConsumerState<ResumeScreen> {
  LiveError? _error;

  bool get _host => widget.to.startsWith('/host/');
  String get _start => _host ? AppRoutes.hostEntry : AppRoutes.join;

  @override
  void initState() {
    super.initState();
    Future.microtask(_resume);
  }

  Future<void> _resume() async {
    if (!mounted) return;
    if (!_host && !widget.to.startsWith('/participant/')) {
      context.go(AppRoutes.landing);
      return;
    }
    setState(() => _error = null);
    try {
      final path = await ref.read(liveSessionProvider).resumeAt(widget.to);
      if (mounted) context.go(path ?? _start);
    } on LiveError catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return PageFrame(
      maxWidth: 520,
      child: switch (error?.code) {
        _ when error == null => const LoadingView(
          label: 'Taking you back to your room',
        ),
        api.CampusPulseErrorCode.participantRemoved => StatusPanel(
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
        _ => ErrorState(
          title: 'Could not get back to your room',
          message: error.message,
          onRetry: _resume,
        ),
      },
    );
  }
}
