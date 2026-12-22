import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../features/dev/foundation_gallery.dart';
import '../../features/entry/host_entry_screen.dart';
import '../../features/entry/identity_screen.dart';
import '../utils/room_links.dart';
import '../../features/entry/join_screen.dart';
import '../../features/entry/landing_screen.dart';
import '../../features/entry/scan_screen.dart';
import '../../features/host/create_room_screen.dart';
import '../../features/host/host_home_screen.dart';
import '../../features/host/participants_screen.dart';
import '../../features/host/room_dashboard_screen.dart';
import '../../features/host/share_room_screen.dart';
import '../../features/host/active_poll_screen.dart';
import '../../features/host/analytics_screen.dart';
import '../../features/host/host_leaderboard_screen.dart';
import '../../features/host/host_qa_screen.dart';
import '../../features/host/live_polls_screen.dart';
import '../../features/host/poll_creator_screen.dart';
import '../../features/host/poll_history_screen.dart';
import '../../features/host/poll_results_screen.dart';
import '../../features/participant/completed_screen.dart';
import '../../features/shell/not_found_screen.dart';
import '../../features/shell/resume_screen.dart';
import '../../features/participant/participant_leaderboard_screen.dart';
import '../../features/participant/participant_qa_screen.dart';
import '../../features/participant/results_screen.dart';
import '../../features/participant/submitted_screen.dart';
import '../../features/participant/voting_screen.dart';
import '../../features/participant/waiting_screen.dart';
import '../../state/session_providers.dart';
import '../config/app_config.dart';
import 'routes.dart';

/// Frontend access rules. Direct URL visits fall back gracefully:
/// host screens need the host role, participant screens need a joined
/// participant, and the nickname step needs a room code.
String? _guard(Ref ref, GoRouterState state) {
  final path = state.uri.path;
  final role = ref.read(roleProvider);
  // A reload in live mode: the app has forgotten who this is, but the key
  // may still be saved here. Ask the server before sending anyone away.
  if (AppConfig.isLive &&
      role == UserRole.none &&
      (path.startsWith('${AppRoutes.hostEntry}/') ||
          path.startsWith('/participant/'))) {
    return AppRoutes.resumeAt(path);
  }
  if (path.startsWith('${AppRoutes.hostEntry}/') && role != UserRole.host) {
    return AppRoutes.hostEntry;
  }
  if (path.startsWith('/participant/') && role != UserRole.participant) {
    return AppRoutes.join;
  }
  if (path == AppRoutes.joinIdentity &&
      ref.read(pendingRoomCodeProvider) == null) {
    return AppRoutes.join;
  }
  return null;
}

Page<void> _page(GoRouterState state, Widget child) => CustomTransitionPage(
  key: state.pageKey,
  child: child,
  transitionDuration: const Duration(milliseconds: 480),
  reverseTransitionDuration: const Duration(milliseconds: 280),
  transitionsBuilder: (context, animation, secondary, child) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    // The old page eases out as the new one rises in.
    final out = CurvedAnimation(parent: secondary, curve: Curves.easeInCubic);
    return FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0).animate(out),
      child: FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.035),
            end: Offset.zero,
          ).animate(curved),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.985, end: 1).animate(curved),
            child: child,
          ),
        ),
      ),
    );
  },
);

GoRoute _screen(String path, Widget Function(GoRouterState state) build) =>
    GoRoute(
      path: path,
      pageBuilder: (context, state) => _page(state, build(state)),
    );

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(roleProvider, (_, _) => refresh.value++);
  ref.listen(pendingRoomCodeProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: AppRoutes.landing,
    refreshListenable: refresh,
    redirect: (context, state) => _guard(ref, state),
    errorPageBuilder: (context, state) => _page(state, const NotFoundScreen()),
    routes: [
      // Public / entry
      _screen(AppRoutes.landing, (_) => const LandingScreen()),
      _screen(AppRoutes.hostEntry, (_) => const HostEntryScreen()),
      // A QR or invite link opens /join?code=CODE: the code is read the
      // same strict way as a scanned one, then looked up.
      _screen(
        AppRoutes.join,
        (s) => JoinScreen(
          linkedCode: RoomLinks.parseCode(s.uri.queryParameters['code']),
        ),
      ),
      _screen(AppRoutes.joinScan, (_) => const ScanScreen()),
      _screen(AppRoutes.joinIdentity, (_) => const IdentityScreen()),

      _screen(
        AppRoutes.resume,
        (s) => ResumeScreen(to: s.uri.queryParameters['to'] ?? ''),
      ),

      // Host
      _screen(AppRoutes.hostHome, (_) => const HostHomeScreen()),
      _screen(AppRoutes.hostCreateRoom, (_) => const CreateRoomScreen()),
      _screen(
        AppRoutes.hostShareRoomPattern,
        (s) => ShareRoomScreen(roomId: s.pathParameters['roomId']!),
      ),
      _screen(
        AppRoutes.hostParticipantsPattern,
        (s) => ParticipantsScreen(roomId: s.pathParameters['roomId']!),
      ),
      // Must precede the :pollId route so "create" is not read as an id.
      _screen(
        AppRoutes.hostPollCreatePattern,
        (s) => PollCreatorScreen(
          roomId: s.pathParameters['roomId']!,
          editPollId: s.uri.queryParameters['edit'],
        ),
      ),
      _screen(
        AppRoutes.hostPollResultsPattern,
        (s) => PollResultsScreen(
          roomId: s.pathParameters['roomId']!,
          pollId: s.pathParameters['pollId']!,
        ),
      ),
      _screen(
        AppRoutes.hostPollPattern,
        (s) => ActivePollScreen(
          roomId: s.pathParameters['roomId']!,
          pollId: s.pathParameters['pollId']!,
        ),
      ),
      _screen(
        AppRoutes.hostHistoryPattern,
        (s) => PollHistoryScreen(roomId: s.pathParameters['roomId']!),
      ),
      _screen(
        AppRoutes.hostPollsPattern,
        (s) => LivePollsScreen(roomId: s.pathParameters['roomId']!),
      ),
      _screen(
        AppRoutes.hostQaPattern,
        (s) => HostQaScreen(roomId: s.pathParameters['roomId']!),
      ),
      _screen(
        AppRoutes.hostLeaderboardPattern,
        (s) => HostLeaderboardScreen(roomId: s.pathParameters['roomId']!),
      ),
      _screen(
        AppRoutes.hostAnalyticsPattern,
        (s) => AnalyticsScreen(roomId: s.pathParameters['roomId']!),
      ),
      _screen(
        AppRoutes.hostRoomPattern,
        (s) => RoomDashboardScreen(roomId: s.pathParameters['roomId']!),
      ),

      // Participant
      _screen(
        AppRoutes.participantWaitingPattern,
        (s) => WaitingScreen(roomId: s.pathParameters['roomId']!),
      ),
      _screen(
        AppRoutes.participantQaPattern,
        (s) => ParticipantQaScreen(roomId: s.pathParameters['roomId']!),
      ),
      _screen(
        AppRoutes.participantLeaderboardPattern,
        (s) =>
            ParticipantLeaderboardScreen(roomId: s.pathParameters['roomId']!),
      ),
      _screen(
        AppRoutes.participantSubmittedPattern,
        (s) => SubmittedScreen(pollId: s.pathParameters['pollId']!),
      ),
      _screen(
        AppRoutes.participantResultsPattern,
        (s) => ParticipantResultsScreen(pollId: s.pathParameters['pollId']!),
      ),
      _screen(
        AppRoutes.participantPollPattern,
        (s) => VotingScreen(pollId: s.pathParameters['pollId']!),
      ),
      _screen(
        AppRoutes.participantCompletedPattern,
        (s) => CompletedScreen(roomId: s.pathParameters['roomId']!),
      ),

      // Development only: absent from release builds.
      if (AppConfig.devTools)
        GoRoute(
          path: AppRoutes.foundation,
          pageBuilder: (context, state) =>
              _page(state, const FoundationGallery()),
        ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
