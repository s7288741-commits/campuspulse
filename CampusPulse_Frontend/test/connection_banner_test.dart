import 'package:campuspulse_frontend/core/theme/app_theme.dart';
import 'package:campuspulse_frontend/core/widgets/connection_banner.dart';
import 'package:campuspulse_frontend/state/session_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final strip = find.textContaining('Connection lost. Reconnecting');

  Future<ProviderContainer> pump(WidgetTester tester) async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const ConnectionBanner(child: Scaffold(body: Text('page'))),
        ),
      ),
    );
    return c;
  }

  testWidgets('no room open: never shown, even while offline', (t) async {
    await pump(t);
    await t.pump(const Duration(seconds: 5));
    expect(strip, findsNothing);
  });

  testWidgets('shown only after 2 s down, hidden again once connected', (
    t,
  ) async {
    final c = await pump(t);
    c.read(currentRoomIdProvider.notifier).set('r1');
    c.read(liveLinkProvider.notifier).set(LiveLink.connecting);
    await t.pump(); // the frame that notices the link is down
    await t.pump(const Duration(milliseconds: 1900));
    expect(strip, findsNothing, reason: 'a page change must not flash it');
    await t.pump(const Duration(milliseconds: 200));
    await t.pump(const Duration(milliseconds: 300));
    expect(strip, findsOneWidget);
    c.read(liveLinkProvider.notifier).set(LiveLink.connected);
    await t.pump(const Duration(milliseconds: 300));
    expect(strip, findsNothing);
  });

  testWidgets('a quick reconnect inside the grace never shows it', (t) async {
    final c = await pump(t);
    c.read(currentRoomIdProvider.notifier).set('r1');
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    c.read(liveLinkProvider.notifier).set(LiveLink.connected);
    await t.pump();
    await t.pump(const Duration(seconds: 5));
    expect(strip, findsNothing);
  });

  testWidgets('removed or expired: those screens explain, no banner', (
    t,
  ) async {
    final c = await pump(t);
    c.read(currentRoomIdProvider.notifier).set('r1');
    c.read(removedRoomsProvider.notifier).add('r1');
    await t.pump();
    await t.pump(const Duration(seconds: 3));
    expect(strip, findsNothing);
    c.read(currentRoomIdProvider.notifier).set('r2');
    c.read(expiredRoomsProvider.notifier).add('r2');
    await t.pump();
    await t.pump(const Duration(seconds: 3));
    expect(strip, findsNothing);
  });
}
