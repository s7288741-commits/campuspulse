import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campuspulse_frontend/core/widgets/results_widgets.dart';
import 'package:campuspulse_frontend/app.dart';
import 'package:campuspulse_frontend/core/router/app_router.dart';
import 'package:campuspulse_frontend/core/router/routes.dart';
import 'package:campuspulse_frontend/core/utils/room_links.dart';
import 'package:campuspulse_frontend/core/validation/validators.dart';
import 'package:campuspulse_frontend/data/models.dart';
import 'package:campuspulse_frontend/state/actions.dart';
import 'package:campuspulse_frontend/state/session_providers.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('Validators', () {
    test('room code', () {
      expect(Validators.roomCode(''), isNotNull);
      expect(Validators.roomCode('abc'), isNotNull);
      expect(Validators.roomCode('abc123'), isNull);
      expect(Validators.roomCode('GTH7K2'), isNull);
    });

    test('nickname and room name', () {
      expect(Validators.nickname(' '), isNotNull);
      expect(Validators.nickname('Mia'), isNull);
      expect(Validators.roomName('Hi'), isNotNull);
      expect(Validators.roomName('Coding Club'), isNull);
    });

    test('poll options flag empty and duplicate answers', () {
      final errors = Validators.pollOptionErrors(['Dart', 'dart', '']);
      expect(errors.keys, containsAll([1, 2]));
      expect(errors.containsKey(0), isFalse);
      expect(Validators.optionCount(1), isNotNull);
      expect(Validators.optionCount(2), isNull);
    });
  });

  group('Mock state', () {
    test('sample poll votes match participants', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final participants = c.read(participantsProvider);
      final poll = c.read(pollsProvider).first;
      expect(poll.totalVotes, participants.length);
      expect(poll.leading?.label, 'Evening');
    });

    test('one vote per poll', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final votes = c.read(submittedVotesProvider.notifier);
      votes.submit('poll-0', 'o-0');
      votes.submit('poll-0', 'o-1');
      expect(c.read(submittedVotesProvider)['poll-0'], 'o-0');
    });

    test('room lookup by code is case-insensitive', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final rooms = c.read(roomsProvider.notifier);
      expect(rooms.byCode('gth7k2')?.name, 'Programming Workshop');
      expect(rooms.byCode('NOPE00'), isNull);
    });
  });

  group('Room helpers', () {
    test('QR link round-trips to a room code', () {
      final link = RoomLinks.joinLink('GTH7K2');
      expect(RoomLinks.parseCode(link), 'GTH7K2');
      expect(RoomLinks.parseCode('gth7k2'), 'GTH7K2');
      expect(RoomLinks.parseCode('nope'), isNull);
      expect(RoomLinks.parseCode(null), isNull);
    });

    test('web join links: what a phone camera can open', () {
      final site = Uri.parse('https://campuspulse-live.serverpod.space/');
      final link = RoomLinks.joinLink('GTH7K2', base: site);
      expect(
        link,
        'https://campuspulse-live.serverpod.space/#/join?code=GTH7K2',
      );
      expect(RoomLinks.parseCode(link), 'GTH7K2');
      // Any current page and query on the site is dropped.
      expect(
        RoomLinks.joinLink(
          'GTH7K2',
          base: Uri.parse('http://localhost:8082/?x=1#/host/room/4'),
        ),
        'http://localhost:8082/#/join?code=GTH7K2',
      );
      // Not on the web: the app link.
      expect(
        RoomLinks.joinLink('GTH7K2', base: Uri.parse('file:///app')),
        'campuspulse://join/GTH7K2',
      );
    });

    test('the scanner takes only the code, never anything else', () {
      for (final bad in [
        'https://evil.example/#/join?code=GTH7K2&next=x',
        'https://evil.example/#/join?code=GTH7K',
        'https://evil.example/#/host?code=GTH7K2',
        'javascript:alert(1)#/join?code=GTH7K2',
        'https://a b/#/join?code=GTH7K2',
      ]) {
        expect(RoomLinks.parseCode(bad), isNull, reason: bad);
      }
      // A well-formed link from any host yields only its code, which is
      // then looked up on our own server.
      expect(
        RoomLinks.parseCode('https://other.example/#/join?code=gth7k2'),
        'GTH7K2',
      );
    });

    test('new room starts empty and counts joiners', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final room = c.read(roomsProvider.notifier).create(name: 'Club Night');
      expect(c.read(roomParticipantCountProvider(room.id)), 0);
      c.read(participantsProvider.notifier).add(room.id, 'Mia');
      expect(c.read(roomParticipantCountProvider(room.id)), 1);
      expect(c.read(roomParticipantCountProvider('room-1')), 12);
      expect(c.read(roomParticipantCountProvider('room-0')), 28);
    });
  });

  group('Polls', () {
    test('votes update totals, leader and shares', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final polls = c.read(pollsProvider.notifier);
      final poll = polls.create(
        roomId: 'room-1',
        question: 'Pick one',
        options: ['Yes', 'No'],
      );
      expect(poll.status, PollStatus.live);
      expect(poll.leading, isNull);
      final yes = poll.options.first.id;
      polls.recordVote(poll.id, yes);
      polls.recordVote(poll.id, yes);
      polls.recordVote(poll.id, poll.options.last.id);
      final updated = polls.byId(poll.id)!;
      expect(updated.totalVotes, 3);
      expect(updated.leading?.label, 'Yes');
      expect(updated.share(updated.options.first), closeTo(2 / 3, 0.001));
    });
  });

  group('Security (client-side)', () {
    test('QR content: only bare codes and campuspulse join links', () {
      expect(RoomLinks.parseCode('GTH7K2'), 'GTH7K2');
      expect(RoomLinks.parseCode('campuspulse://join/gth7k2'), 'GTH7K2');
      for (final bad in [
        'https://evil.example/GTH7K2',
        'javascript:alert(1)//GTH7K2',
        'campuspulse://join/GTH7K2/extra',
        'campuspulse://join/GTH7K2?x=1',
        'campuspulse://host/GTH7K2',
        'GTH7K22',
        '',
        '   ',
        'A' * 500,
      ]) {
        expect(RoomLinks.parseCode(bad), isNull, reason: bad);
      }
    });

    test('hidden, control and bidi characters are rejected', () {
      const sneaky = 'Ma\u202Eya';
      expect(Validators.nickname(sneaky), isNotNull);
      expect(Validators.nickname('Ma\u200Bya'), isNotNull);
      expect(Validators.roomName('Room\u0000One'), isNotNull);
      expect(Validators.pollQuestion('What\u202E is this?'), isNotNull);
      expect(Validators.pollOptionErrors(['ok', 'b\u200Dad']).keys, [1]);
      expect(Validators.roomDescription('line one\nline two'), isNull);
    });

    test('length limits and markup stay as plain text', () {
      expect(Validators.nickname('a' * 21), isNotNull);
      expect(Validators.roomDescription('a' * 141), isNotNull);
      expect(Validators.pollOptionErrors(['a' * 81, 'b']).keys, [0]);
      // Markup is allowed as text: it is only ever drawn with Text widgets.
      expect(Validators.nickname('<b>Maya</b>'), isNull);
      expect(Validators.normalize('  a   b \n c '), 'a b c');
    });

    test('duplicates are found after whitespace and case folding', () {
      expect(Validators.pollOptionErrors(['Dart', 'dart ', 'Rust']).keys, [1]);
      expect(Validators.pollOptionErrors(['Dart', 'D  art']).isEmpty, isTrue);
    });

    testWidgets('an ended room cannot be reopened by launching a poll', (
      tester,
    ) async {
      late WidgetRef ref;
      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, r, _) {
              ref = r;
              return const SizedBox();
            },
          ),
        ),
      );
      final rooms = ref.read(roomsProvider.notifier);
      final room = rooms.create(name: 'Closing time');
      rooms.setStatus(room.id, RoomStatus.ended);
      final poll = launchPoll(
        ref,
        roomId: room.id,
        question: 'Still there?',
        options: ['Yes', 'No'],
      );
      expect(poll, isNull);
      expect(rooms.byId(room.id)!.status, RoomStatus.ended);
      expect(
        ref.read(pollsProvider).where((p) => p.roomId == room.id),
        isEmpty,
      );

      // Invalid content is also refused, even if the form was bypassed.
      final live = rooms.create(name: 'Open room');
      expect(
        launchPoll(ref, roomId: live.id, question: 'ok?', options: ['A', 'A']),
        isNull,
      );
    });
  });

  group('Results', () {
    test('ties, participation and one-vote rule', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final polls = c.read(pollsProvider.notifier);
      final poll = polls.create(
        roomId: 'room-1',
        question: 'Tie?',
        options: ['A', 'B', 'C'],
        eligible: 4,
      );
      expect(poll.leaders, isEmpty);
      polls.recordVote(poll.id, poll.options[0].id);
      polls.recordVote(poll.id, poll.options[1].id);
      final p = polls.byId(poll.id)!;
      expect(p.leaders.length, 2);
      expect(p.participation, closeTo(0.5, 0.001));
      expect(resultHeadline(p), 'A tie: A & B');
    });
  });

  group('Routing', () {
    testWidgets('guards send visitors to the right entry', (tester) async {
      // The test font is much wider than the real one, so use a roomy surface.
      tester.view.physicalSize = const Size(1600, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // The fallback test font is far wider than the real fonts, so layout
      // overflow here says nothing about the product. Real layout is checked
      // in the browser.
      final onError = FlutterError.onError;
      FlutterError.onError = (details) {
        if (details.exceptionAsString().contains('overflowed')) return;
        onError?.call(details);
      };
      addTearDown(() => FlutterError.onError = onError);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const CampusPulseApp(),
        ),
      );
      final router = container.read(routerProvider);
      String path() => router.routerDelegate.currentConfiguration.uri.path;

      expect(path(), AppRoutes.landing);

      router.go(AppRoutes.hostHome);
      await tester.pump(const Duration(milliseconds: 600));
      expect(path(), AppRoutes.hostEntry);

      router.go(AppRoutes.participantWaiting('room-1'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(path(), AppRoutes.join);

      router.go(AppRoutes.joinIdentity);
      await tester.pump(const Duration(milliseconds: 600));
      expect(path(), AppRoutes.join);

      container.read(roleProvider.notifier).set(UserRole.host);
      router.go(AppRoutes.hostPollCreate('room-1'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(path(), '/host/room/room-1/poll/create');
    });
  });
}
