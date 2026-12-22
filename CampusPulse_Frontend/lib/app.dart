import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/config/app_config.dart';
import 'core/router/app_router.dart';
import 'core/widgets/connection_banner.dart';
import 'data/mock/mock_simulation.dart';
import 'core/theme/app_theme.dart';
import 'state/live_session.dart';

class CampusPulseApp extends ConsumerWidget {
  const CampusPulseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Live mode: open the server connection for the app's lifetime.
    if (AppConfig.isLive) ref.watch(liveSessionProvider);
    return MaterialApp.router(
      title: 'CampusPulse',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      themeMode: ThemeMode.dark,
      routerConfig: ref.watch(routerProvider),
      scrollBehavior: const _AppScrollBehavior(),
      // The simulated audience only exists with sample data.
      builder: (context, child) => AppConfig.isLive
          ? ConnectionBanner(child: child!)
          : MockSimulation(child: child!),
    );
  }
}

/// Lets mouse and trackpad drag-scroll like touch (useful on web/desktop).
class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}
