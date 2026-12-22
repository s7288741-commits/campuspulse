// End-to-end check of the live layer against a real CampusPulse server.
//
// Runs only when the app is built for live mode:
//   flutter test test/live \
//     --dart-define=CAMPUSPULSE_SERVER=http://localhost:8080/
// Without the define every test here is skipped (the normal `flutter test`
// run uses the sample data and does not need a server).
//
// Each "device" is its own ProviderContainer with its own LiveSession,
// client and credential store, exactly what one browser tab would hold.

import 'package:campuspulse_client/campuspulse_client.dart' as api;
import 'package:campuspulse_frontend/core/config/app_config.dart';
import 'package:campuspulse_frontend/core/router/routes.dart';
import 'package:campuspulse_frontend/data/backend/credential_store.dart';
import 'package:campuspulse_frontend/data/backend/tab_store.dart';
import 'package:campuspulse_frontend/data/models.dart';
import 'package:campuspulse_frontend/state/actions.dart';
import 'package:campuspulse_frontend/state/live_session.dart';
import 'package:campuspulse_frontend/state/qa_providers.dart';
import 'package:campuspulse_frontend/state/session_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _skip = AppConfig.isLive
    ? false
    : 'needs --dart-define=CAMPUSPULSE_SERVER';

/// One simulated device.
class Device {
  /// [name] is the browser (its saved keys); [tab] is the tab. A new
  /// Device with the same two is that tab after a page reload.
  Device(String name, {TabStore? tab}) : this._(name, tab ?? MemoryTabStore());

  Device._(this.name, this.tab)
    : container = ProviderContainer(
        overrides: [
          liveSessionProvider.overrideWith(
            (ref) => startLiveSession(
              ref,
              client: api.Client(AppConfig.serverUrl),
              store: CredentialStore(namespace: 'test.$name'),
              tab: tab,
            ),
          ),
        ],
      );

  final String name;
  final TabStore tab;
  final ProviderContainer container;

  LiveSession get live => container.read(liveSessionProvider);
  T read<T>(ProviderListenable<T> p) => container.read(p);

  Poll? poll(String id) => read(pollsProvider.notifier).byId(id);
  Room? room(String id) => read(roomsProvider.notifier).byId(id);
  List<Question> questions(String roomId) =>
      read(roomQuestionsProvider(roomId));

  bool _disposed = false;

  /// Safe to call twice (a test may "close" a device, then tear down).
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    container.dispose();
  }
}

/// Waits until [check] holds (stream events arrive asynchronously).
Future<void> until(
  String what,
  bool Function() check, {
  Duration timeout = const Duration(seconds: 8),
}) async {
  final end = DateTime.now().add(timeout);
  while (!check()) {
    if (DateTime.now().isAfter(end)) fail('Timed out waiting for: $what');
    await Future<void>.delayed(const Duration(milliseconds: 25));
  }
}

Matcher throwsLive(api.CampusPulseErrorCode code) =>
    throwsA(isA<LiveError>().having((e) => e.code, 'code', code));

List<int> votes(Poll p) => [for (final o in p.options) o.votes];

void main() {
  setUpAll(() => SharedPreferences.setMockInitialValues({}));

  test(
    'host and two participants: a full live session',
    () async {
      final devices = <Device>[];
      Device device(String name) {
        final d = Device(name);
        devices.add(d);
        return d;
      }

      addTearDown(() {
        for (final d in devices) {
          d.dispose();
        }
      });

      // ---- Host creates a room ------------------------------------------
      final host = device('host');
      final room = await host.live.createRoom(
        '  Live   check room ',
        'Line one\nline two',
      );
      expect(room.name, 'Live check room', reason: 'text is normalised');
      expect(room.description, 'Line one line two');
      expect(room.status, RoomStatus.waiting);
      expect(room.code, hasLength(6));
      expect(host.read(hostedRoomIdsProvider), contains(room.id));
      host.read(currentRoomIdProvider.notifier).set(room.id);
      await until(
        'host stream connected',
        () => host.read(liveLinkProvider) == LiveLink.connected,
      );

      // ---- Participants look the room up and join ------------------------
      final ada = device('ada');
      await expectLater(
        ada.live.previewRoom('ZZZZZZ'),
        throwsLive(api.CampusPulseErrorCode.roomNotFound),
      );
      final preview = await ada.live.previewRoom(room.code.toLowerCase());
      expect(preview.id, room.id);
      expect(preview.name, 'Live check room');
      expect(ada.read(hostedRoomIdsProvider), isEmpty);

      final adaRoom = await ada.live.joinRoom(room.code, 'Ada');
      expect(adaRoom, room.id);
      expect(ada.read(roleProvider), UserRole.participant);
      expect(ada.read(currentRoomIdProvider), room.id);
      final adaId = ada.read(currentParticipantIdProvider)!;
      await until(
        'ada stream connected',
        () => ada.read(liveLinkProvider) == LiveLink.connected,
      );

      final bob = device('bob');
      await bob.live.joinRoom(room.code, 'Bob');
      final bobId = bob.read(currentParticipantIdProvider)!;
      await expectLater(
        device('eve').live.joinRoom(room.code, 'ada'),
        throwsLive(api.CampusPulseErrorCode.nicknameTaken),
      );

      await until(
        'host sees 2 participants',
        () => host.read(participantsForRoomProvider(room.id)).length == 2,
      );
      await until(
        'ada sees bob join',
        () => ada.read(participantsForRoomProvider(room.id)).length == 2,
      );
      expect(
        [for (final p in bob.read(participantsForRoomProvider(room.id))) p.id],
        [adaId, bobId],
        reason: 'snapshot lists people in join order',
      );

      // ---- Host launches a timed poll -----------------------------------
      final poll = await host.live.launchPoll(
        roomId: room.id,
        question: 'Best snack?',
        options: ['Chips', ' Fruit ', 'Cake'],
        durationSeconds: 60,
      );
      expect(poll.status, PollStatus.live);
      expect(
        [for (final o in poll.options) o.label],
        ['Chips', 'Fruit', 'Cake'],
      );
      expect(poll.eligible, 2);
      expect(host.room(room.id)!.status, RoomStatus.live);
      for (final d in [ada, bob]) {
        await until(
          '${d.name} sees the poll live',
          () => d.poll(poll.id)?.status == PollStatus.live,
        );
        expect(d.poll(poll.id)!.timer, isNotNull);
        expect(
          d
              .poll(poll.id)!
              .timer!
              .remainingMs(d.read(serverClockProvider).now()),
          inInclusiveRange(55000, 60000),
        );
        expect(d.room(room.id)!.status, RoomStatus.live);
      }

      // ---- Voting -------------------------------------------------------
      final fruit = poll.options[1].id;
      final chips = poll.options[0].id;
      expect(
        await ada.live.submitVote(ada.poll(poll.id)!, fruit),
        VoteResult.accepted,
      );
      expect(ada.read(submittedVotesProvider)[poll.id], fruit);
      expect(
        await ada.live.submitVote(ada.poll(poll.id)!, chips),
        VoteResult.alreadyVoted,
      );
      await until(
        'host counts 1 vote',
        () => votes(host.poll(poll.id)!).toString() == '[0, 1, 0]',
      );
      await until(
        'bob sees "1 vote in"',
        () => bob.poll(poll.id)!.totalVotes == 1,
      );
      expect(votes(bob.poll(poll.id)!), [
        0,
        0,
        0,
      ], reason: 'participants never get per-option counts before the reveal');

      // Pause: votes are refused until the host resumes.
      await host.live.pauseTimer(host.poll(poll.id)!);
      await until(
        'bob sees the pause',
        () => bob.poll(poll.id)!.timer!.isPaused,
      );
      expect(votes(host.poll(poll.id)!), [
        0,
        1,
        0,
      ], reason: 'a timer change carries no counts; the host keeps its own');
      expect(
        await bob.live.submitVote(bob.poll(poll.id)!, chips),
        VoteResult.paused,
      );
      await host.live.resumeTimer(host.poll(poll.id)!);
      await until(
        'bob sees the resume',
        () => !bob.poll(poll.id)!.timer!.isPaused,
      );
      expect(
        await bob.live.submitVote(bob.poll(poll.id)!, chips),
        VoteResult.accepted,
      );
      await until(
        'host counts 2 votes',
        () => votes(host.poll(poll.id)!).toString() == '[1, 1, 0]',
      );
      expect(host.poll(poll.id)!.totalVotes, 2);

      // ---- Q&A ----------------------------------------------------------
      expect(
        await ada.live.submitQuestion(room.id, 'What time is lunch today?'),
        QuestionSubmitResult.accepted,
      );
      await until('host sees the pending question', () {
        final q = host.questions(room.id);
        return q.length == 1 && q.single.status == QuestionStatus.pending;
      });
      final question = host.questions(room.id).single;
      expect(question.authorNickname, 'Ada');
      expect(ada.questions(room.id).single.id, question.id);
      expect(
        bob.questions(room.id),
        isEmpty,
        reason: 'pending questions are for the host and the author only',
      );
      expect(
        await bob.live.submitQuestion(room.id, 'what time is LUNCH today'),
        QuestionSubmitResult.duplicate,
      );

      await host.live.moderateQuestion(question, ModerationAction.approve);
      await until('bob sees the approved question', () {
        final q = bob.questions(room.id);
        return q.length == 1 && q.single.status == QuestionStatus.approved;
      });
      await bob.live.upvoteQuestion(bob.questions(room.id).single);
      final bobView = bob.questions(room.id).single;
      expect(bobView.upvotes, 1);
      expect(bobView.upvotedBy(bobId), isTrue);
      await until(
        'ada sees 1 upvote',
        () => ada.questions(room.id).single.upvotes == 1,
      );
      expect(ada.questions(room.id).single.upvotedBy(adaId), isFalse);
      await expectLater(
        ada.live.upvoteQuestion(ada.questions(room.id).single),
        throwsLive(api.CampusPulseErrorCode.ownQuestion),
      );
      await expectLater(
        bob.live.upvoteQuestion(bob.questions(room.id).single),
        throwsLive(api.CampusPulseErrorCode.alreadyUpvoted),
      );

      await host.live.moderateQuestion(
        host.questions(room.id).single,
        ModerationAction.pin,
      );
      await until(
        'bob sees it pinned',
        () => bob.questions(room.id).single.pinned,
      );
      await host.live.moderateQuestion(
        host.questions(room.id).single,
        ModerationAction.hide,
      );
      await until(
        'bob no longer sees it',
        () => bob.questions(room.id).isEmpty,
      );
      await until(
        'ada still sees her own question, hidden',
        () => ada.questions(room.id).single.status == QuestionStatus.hidden,
      );

      // ---- Reveal -------------------------------------------------------
      await host.live.revealResults(host.poll(poll.id)!);
      expect(host.poll(poll.id)!.status, PollStatus.revealed);
      for (final d in [ada, bob]) {
        await until(
          '${d.name} sees the results',
          () => d.poll(poll.id)!.status == PollStatus.revealed,
        );
        expect(votes(d.poll(poll.id)!), [1, 1, 0]);
      }
      expect(
        await bob.live.submitVote(bob.poll(poll.id)!, chips),
        VoteResult.closed,
      );

      // ---- A second poll, then both sides reload -------------------------
      final second = await host.live.launchPoll(
        roomId: room.id,
        question: 'Another round?',
        options: ['Yes', 'No'],
      );
      await until(
        'ada sees poll 2',
        () => ada.poll(second.id)?.status == PollStatus.live,
      );
      expect(
        await ada.live.submitVote(ada.poll(second.id)!, second.options[0].id),
        VoteResult.accepted,
      );

      // The host's tab reloads: rooms and counts come back from the server.
      host.dispose();
      devices.remove(host);
      final host2 = device('host');
      host2.live; // starts the session; it restores the hosted rooms
      await until('host room restored', () => host2.room(room.id) != null);
      expect(host2.read(hostedRoomIdsProvider), contains(room.id));
      await until(
        'earlier poll counts restored (getPollResults)',
        () =>
            host2.poll(poll.id) != null &&
            votes(host2.poll(poll.id)!).toString() == '[1, 1, 0]',
      );
      expect(host2.poll(second.id)!.totalVotes, 1);
      expect(host2.read(participantsForRoomProvider(room.id)), hasLength(2));

      // Ada's tab reloads: she rejoins with the token saved on her device.
      ada.dispose();
      devices.remove(ada);
      final ada2 = device('ada');
      final resumed = await ada2.live.resume(room.code);
      expect(resumed, room.id);
      expect(ada2.read(currentParticipantIdProvider), adaId);
      expect(ada2.read(nicknameProvider), 'Ada');
      expect(
        ada2.read(submittedVotesProvider)[second.id],
        second.options[0].id,
        reason: 'her vote in the current poll is known again',
      );
      expect(
        await bob.live.resume(room.code),
        isNotNull,
        reason: 'bob saved his own token too',
      );

      // ---- Host ends the room -------------------------------------------
      host2.read(currentRoomIdProvider.notifier).set(room.id);
      await host2.live.endRoom(room.id);
      for (final d in [ada2, bob]) {
        await until(
          '${d.name} sees the room end',
          () => d.room(room.id)!.status == RoomStatus.ended,
        );
      }
      await until(
        'ada stream closed for good',
        () => ada2.read(liveLinkProvider) == LiveLink.offline,
      );
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      expect(
        ada2.read(liveLinkProvider),
        LiveLink.offline,
        reason: 'no reconnect after the room ended',
      );
      await expectLater(
        bob.live.submitQuestion(room.id, 'Anything after the end?'),
        throwsLive(api.CampusPulseErrorCode.roomEnded),
      );
    },
    skip: _skip,
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test(
    'host locks the room and removes a participant',
    () async {
      final devices = <Device>[];
      Device device(String name) {
        final d = Device(name);
        devices.add(d);
        return d;
      }

      addTearDown(() {
        for (final d in devices) {
          d.dispose();
        }
      });

      final host = device('host-lock');
      final room = await host.live.createRoom('Lock and remove', '');
      host.read(currentRoomIdProvider.notifier).set(room.id);
      final ada = device('ada-lock');
      await ada.live.joinRoom(room.code, 'Ada');
      final bob = device('bob-lock');
      await bob.live.joinRoom(room.code, 'Bob');
      final bobId = bob.read(currentParticipantIdProvider)!;
      for (final d in [host, ada, bob]) {
        await until(
          '${d.name} connected',
          () => d.read(liveLinkProvider) == LiveLink.connected,
        );
      }

      // Duplicate names, any case: the exact message the UI shows.
      try {
        await device('eve-lock').live.joinRoom(room.code, ' ADA ');
        fail('a duplicate name must be refused');
      } on LiveError catch (e) {
        expect(e.code, api.CampusPulseErrorCode.nicknameTaken);
        expect(e.message, 'Name taken, try another.');
      }

      // ---- Lock: new people are refused, everyone sees the change -------
      await host.live.setRoomLock(room.id, locked: true);
      await until('ada sees the lock', () => ada.room(room.id)!.locked);
      try {
        await device('cleo-lock').live.joinRoom(room.code, 'Cleo');
        fail('a locked room must refuse joins');
      } on LiveError catch (e) {
        expect(e.code, api.CampusPulseErrorCode.roomLocked);
        expect(e.message, 'This room is locked. Ask the host to unlock it.');
      }
      final poll = await host.live.launchPoll(
        roomId: room.id,
        question: 'Still working?',
        options: ['Yes', 'No'],
      );
      await until('ada sees the poll', () => ada.poll(poll.id) != null);
      expect(
        await ada.live.submitVote(ada.poll(poll.id)!, poll.options[0].id),
        VoteResult.accepted,
        reason: 'members of a locked room keep taking part',
      );
      await host.live.setRoomLock(room.id, locked: false);
      await until('ada sees the unlock', () => !ada.room(room.id)!.locked);
      await device('cleo-lock').live.joinRoom(room.code, 'Cleo');

      // ---- Remove Bob ----------------------------------------------------
      await until('bob sees the poll', () => bob.poll(poll.id) != null);
      await host.live.removeParticipant(room.id, bobId);
      expect(
        host.read(participantsForRoomProvider(room.id)).map((p) => p.nickname),
        isNot(contains('Bob')),
      );
      await until(
        'ada sees bob leave',
        () => !ada
            .read(participantsForRoomProvider(room.id))
            .any((p) => p.id == bobId),
      );
      await until(
        'bob is told he was removed',
        () => bob.read(removedRoomsProvider).contains(room.id),
      );
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      expect(
        bob.read(liveLinkProvider),
        LiveLink.offline,
        reason: 'no reconnect after removal',
      );
      bob.dispose();
      devices.remove(bob);
      final again = device('bob-lock'); // same device storage as before
      expect(
        await again.live.resume(room.code),
        isNull,
        reason: "bob's saved credential was forgotten",
      );
      await until(
        'host sees the new expected count',
        () => host.poll(poll.id)!.eligible == 1,
      );
      expect(
        host.poll(poll.id)!.eligible,
        1,
        reason: 'launched with Ada and Bob; Bob had not voted, so only Ada is expected',
      );
    },
    skip: _skip,
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test(
    'host queues polls and moves on with Next poll',
    () async {
      final host = Device('host-next');
      final ada = Device('ada-next');
      addTearDown(host.dispose);
      addTearDown(ada.dispose);

      final room = await host.live.createRoom('Next poll', '');
      host.read(currentRoomIdProvider.notifier).set(room.id);
      await ada.live.joinRoom(room.code, 'Ada');
      await until(
        'ada connected',
        () => ada.read(liveLinkProvider) == LiveLink.connected,
      );

      final first = await host.live.saveDraft(
        roomId: room.id,
        question: 'First?',
        options: ['A', 'B'],
      );
      final second = await host.live.saveDraft(
        roomId: room.id,
        question: 'Second?',
        options: ['C', 'D'],
      );
      expect(first.status, PollStatus.draft);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(ada.poll(first.id), isNull, reason: 'drafts stay private');

      await host.live.startDraft(host.poll(first.id)!);
      await until('ada sees the first poll', () => ada.poll(first.id) != null);
      await ada.live.submitVote(ada.poll(first.id)!, first.options[0].id);
      await host.live.revealResults(host.poll(first.id)!);
      await until(
        'ada sees the results',
        () => ada.poll(first.id)!.status == PollStatus.revealed,
      );

      final next = await host.live.startNextPoll(host.poll(first.id)!);
      expect(next.id, second.id);
      final repeat = await host.live.startNextPoll(host.poll(first.id)!);
      expect(repeat.id, second.id, reason: 'a second click starts nothing');
      await until(
        'ada sees the second poll',
        () => ada.poll(second.id)?.status == PollStatus.live,
      );
      expect(ada.poll(first.id)!.status, PollStatus.revealed);
      expect(votes(ada.poll(first.id)!), [1, 0], reason: 'results kept');

      try {
        await host.live.startNextPoll(host.poll(second.id)!);
        fail('nothing is saved, so there is no next poll');
      } on LiveError catch (e) {
        expect(e.code, api.CampusPulseErrorCode.noNextPoll);
        expect(e.message, 'There is no saved poll left. Create a new one.');
      }
      expect(host.poll(second.id)!.status, PollStatus.live);
      await expectLater(
        ada.live.startNextPoll(ada.poll(second.id)!),
        throwsLive(api.CampusPulseErrorCode.forbidden),
        reason: 'participants have no host access',
      );
    },
    skip: _skip,
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test(
    'every poll kind, quiz secrecy and the leaderboard',
    () async {
      final host = Device('host-kinds');
      final ada = Device('ada-kinds');
      final bob = Device('bob-kinds');
      addTearDown(host.dispose);
      addTearDown(ada.dispose);
      addTearDown(bob.dispose);

      final room = await host.live.createRoom('Kinds', '');
      host.read(currentRoomIdProvider.notifier).set(room.id);
      await ada.live.joinRoom(room.code, 'Ada');
      await bob.live.joinRoom(room.code, 'Bob');
      for (final d in [host, ada, bob]) {
        await until(
          '${d.name} connected',
          () => d.read(liveLinkProvider) == LiveLink.connected,
        );
      }

      Future<Poll> launch(
        PollKind kind, {
        List<String> options = const [],
        int? correct,
      }) async {
        final p = await host.live.launchPoll(
          roomId: room.id,
          question: '${kind.label}?',
          options: options,
          kind: kind,
          correctOption: correct,
        );
        await until('ada sees ${kind.name}', () => ada.poll(p.id) != null);
        await until('bob sees ${kind.name}', () => bob.poll(p.id) != null);
        expect(ada.poll(p.id)!.kind, kind);
        return p;
      }

      // ---- Multiple answers ----------------------------------------------
      final multi = await launch(
        PollKind.multiChoice,
        options: ['Tea', 'Coffee', 'Juice'],
      );
      final ids = [for (final o in multi.options) o.id];
      expect(
        await ada.live.submitChoices(ada.poll(multi.id)!, [ids[0], ids[2]]),
        VoteResult.accepted,
      );
      expect(
        await bob.live.submitChoices(bob.poll(multi.id)!, [ids[0]]),
        VoteResult.accepted,
      );
      expect(
        await ada.live.submitChoices(ada.poll(multi.id)!, [ids[1]]),
        VoteResult.alreadyVoted,
      );
      await host.live.revealResults(host.poll(multi.id)!);
      await until(
        'ada sees multi results',
        () => ada.poll(multi.id)!.status == PollStatus.revealed,
      );
      expect(ada.poll(multi.id)!.totalVotes, 2, reason: 'people, not picks');
      expect(votes(ada.poll(multi.id)!), [2, 0, 1]);
      expect(
        ada
            .poll(multi.id)!
            .answerLabel(ada.read(submittedVotesProvider)[multi.id]!),
        'Tea, Juice',
      );

      // ---- Rating ----------------------------------------------------------
      final rating = await launch(PollKind.rating);
      expect(rating.options.map((o) => o.label), ['1', '2', '3', '4', '5']);
      await ada.live.submitVote(ada.poll(rating.id)!, rating.options[3].id);
      await bob.live.submitVote(bob.poll(rating.id)!, rating.options[4].id);
      await host.live.revealResults(host.poll(rating.id)!);
      await until(
        'bob sees the average',
        () => bob.poll(rating.id)!.average != null,
      );
      expect(bob.poll(rating.id)!.average, 4.5);

      // ---- Word cloud ------------------------------------------------------
      final words = await launch(PollKind.wordCloud);
      await ada.live.submitText(ada.poll(words.id)!, 'Pizza!');
      await bob.live.submitText(bob.poll(words.id)!, '  pizza ');
      try {
        await ada.live.submitText(
          ada.poll(words.id)!,
          'way too many words here',
        );
        fail('the server must refuse a long answer');
      } on LiveError catch (e) {
        // Input is checked before anything is read from the database.
        expect(e.code, api.CampusPulseErrorCode.invalidInput);
        expect(e.message, contains('at most 3 words'));
      }
      await host.live.revealResults(host.poll(words.id)!);
      await until(
        'ada sees the words',
        () => ada.poll(words.id)!.words.isNotEmpty,
      );
      expect(ada.poll(words.id)!.words.single.word, 'pizza');
      expect(ada.poll(words.id)!.words.single.count, 2);

      // ---- Quiz ------------------------------------------------------------
      final q = await launch(
        PollKind.quiz,
        options: ['Lyon', 'Paris', 'Nice'],
        correct: 1,
      );
      for (final d in [host, ada, bob]) {
        expect(
          d.poll(q.id)!.options.every((o) => o.isCorrect == null),
          isTrue,
          reason: '${d.name} must not know the answer before the reveal',
        );
      }
      await ada.live.submitVote(ada.poll(q.id)!, q.options[1].id); // right
      await bob.live.submitVote(bob.poll(q.id)!, q.options[0].id); // wrong
      var board = await bob.live.leaderboard(room.id);
      expect(board.revealedQuizzes, 0);
      await host.live.revealResults(host.poll(q.id)!);
      await until(
        'bob learns the answer',
        () => bob.poll(q.id)!.correctOption != null,
      );
      expect(bob.poll(q.id)!.correctOption!.label, 'Paris');
      board = await bob.live.leaderboard(room.id);
      expect(
        [for (final e in board.entries) '${e.nickname}:${e.points}:${e.rank}'],
        ['Ada:1:1', 'Bob:0:2'],
      );

      // ---- A reload remembers the answer ------------------------------------
      final q2 = await launch(PollKind.multiChoice, options: ['X', 'Y']);
      await ada.live.submitChoices(ada.poll(q2.id)!, [q2.options[1].id]);
      ada.dispose();
      final again = Device('ada-kinds'); // same device storage
      addTearDown(again.dispose);
      expect(await again.live.resume(room.code), room.id);
      await until(
        'the reloaded device knows it answered',
        () => again.read(submittedVotesProvider)[q2.id] != null,
      );
      expect(again.read(submittedVotesProvider)[q2.id], q2.options[1].id);
    },
    skip: _skip,
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test(
    'host analytics and the answers export come from the server',
    () async {
      final host = Device('host-report');
      final ada = Device('ada-report');
      final bob = Device('bob-report');
      addTearDown(host.dispose);
      addTearDown(ada.dispose);
      addTearDown(bob.dispose);

      final room = await host.live.createRoom('Report room', '');
      host.read(currentRoomIdProvider.notifier).set(room.id);
      await ada.live.joinRoom(room.code, 'Ada');
      await bob.live.joinRoom(room.code, '=Bob');

      final empty = await host.live.analytics(room.id);
      expect(empty.fromServer, isTrue);
      expect(empty.totalParticipants, 2);
      expect(empty.isEmpty, isTrue);

      final quiz = await host.live.launchPoll(
        roomId: room.id,
        question: 'Capital of France?',
        options: ['Lyon', 'Paris'],
        kind: PollKind.quiz,
        correctOption: 1,
      );
      await until('ada sees quiz', () => ada.poll(quiz.id) != null);
      expect(
        await ada.live.submitVote(ada.poll(quiz.id)!, quiz.options[1].id),
        VoteResult.accepted,
      );
      await host.live.revealResults(host.poll(quiz.id)!);
      final words = await host.live.launchPoll(
        roomId: room.id,
        question: 'One word?',
        options: const [],
        kind: PollKind.wordCloud,
      );
      await until('bob sees words', () => bob.poll(words.id) != null);
      expect(
        await bob.live.submitText(bob.poll(words.id)!, 'Pizza, please'),
        VoteResult.accepted,
      );

      final a = await host.live.analytics(room.id);
      expect(a.fromServer, isTrue);
      expect(a.totalParticipants, 2);
      expect(a.activeParticipants, 2);
      expect(a.totalPolls, 2);
      expect(a.totalVotes, 2);
      expect(a.pollStats.map((s) => s.poll.question), [
        'Capital of France?',
        'One word?',
      ]);
      expect(a.pollStats.map((s) => s.votes), [1, 1]);
      // Each of the 2 people answered exactly 1 of the 2 polls.
      expect(a.answersPerParticipant, [0, 2, 0]);

      final f = await host.live.exportAnswers(room.id);
      expect(f.rows, 2);
      final lines = f.content.split('\r\n');
      expect(lines.first, startsWith('room_id,room_code,poll_id,'));
      expect(lines, hasLength(3));
      expect(
        lines[1],
        contains(',quiz,Capital of France?,Ada,in_room,Paris,1,'),
      );
      // A nickname that a spreadsheet would run as a formula is defused,
      // and the answer with a comma is quoted.
      expect(lines[2], contains(",word_cloud,One word?,'=Bob,in_room,"));
      expect(lines[2], contains('"pizza, please"'));

      // Participants cannot read either.
      await expectLater(
        ada.live.analytics(room.id),
        throwsLive(api.CampusPulseErrorCode.forbidden),
      );
      await expectLater(
        ada.live.exportAnswers(room.id),
        throwsLive(api.CampusPulseErrorCode.forbidden),
      );
    },
    skip: _skip,
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test('a page reload brings back the same person at the same place', () async {
    final devices = <Device>[];
    Device open(String browser, {TabStore? tab}) {
      final d = Device(browser, tab: tab);
      devices.add(d);
      return d;
    }

    addTearDown(() {
      for (final d in devices) {
        d.dispose();
      }
    });

    final host = open('reload.host');
    final room = await host.live.createRoom('Reload room', '');
    host.read(currentRoomIdProvider.notifier).set(room.id);

    // Two people in two tabs of the same browser.
    final ada = open('reload.shared');
    final bob = open('reload.shared');
    await ada.live.joinRoom(room.code, 'Ada');
    await bob.live.joinRoom(room.code, 'Bob');
    final adaId = ada.read(currentParticipantIdProvider);
    final poll = await host.live.launchPoll(
      roomId: room.id,
      question: 'Pick some',
      options: ['Tea', 'Milk', 'Coffee'],
      kind: PollKind.multiChoice,
    );
    await until('ada sees it', () => ada.poll(poll.id) != null);
    final picks = [poll.options.first.id, poll.options.last.id];
    await ada.live.submitChoices(ada.poll(poll.id)!, picks);

    final results = AppRoutes.participantResults(poll.id);
    ada.dispose();
    final adaAgain = open('reload.shared', tab: ada.tab);
    expect(await adaAgain.live.resumeAt(results), results);
    expect(adaAgain.read(currentParticipantIdProvider), adaId);
    expect(adaAgain.read(nicknameProvider), 'Ada');
    expect(adaAgain.read(roleProvider), UserRole.participant);
    expect(adaAgain.read(submittedVotesProvider)[poll.id], picks.join(','));
    await until(
      'the stream is open again',
      () => adaAgain.read(liveLinkProvider) == LiveLink.connected,
    );
    // An unknown poll leads to the waiting room, not to an error.
    expect(
      await adaAgain.live.resumeAt(AppRoutes.participantPoll('999999999')),
      AppRoutes.participantWaiting(room.id),
    );

    // The host's tab, on the poll's page.
    final page = AppRoutes.hostPoll(room.id, poll.id);
    host.dispose();
    final hostAgain = open('reload.host');
    expect(await hostAgain.live.resumeAt(page), page);
    expect(hostAgain.read(roleProvider), UserRole.host);
    expect(hostAgain.poll(poll.id)!.question, 'Pick some');

    // Someone with no saved key gets nothing, on either side.
    final stranger = open('reload.stranger');
    expect(await stranger.live.resumeAt(page), isNull);
    expect(await stranger.live.resumeAt(results), isNull);
    expect(stranger.read(roleProvider), UserRole.none);
    // A host cannot open a room that is not theirs.
    final other = open('reload.other');
    await other.live.createRoom('Other room', '');
    expect(await other.live.resumeAt(page), AppRoutes.hostHome);

    // Removed while away: the reload says so; joining again under a new
    // name works at once, with a live stream.
    final bobRoom = room.id;
    await hostAgain.live.removeParticipant(
      room.id,
      hostAgain
          .read(participantsForRoomProvider(room.id))
          .firstWhere((p) => p.nickname == 'Bob')
          .id,
    );
    await until(
      'bob is told',
      () => bob.read(removedRoomsProvider).contains(bobRoom),
    );
    await bob.live.joinRoom(room.code, 'Bobby');
    expect(bob.read(removedRoomsProvider), isEmpty);
    await until(
      'bob is live again without a reload',
      () => bob.read(liveLinkProvider) == LiveLink.connected,
    );
    await hostAgain.live.revealResults(hostAgain.poll(poll.id)!);
    await until(
      'bob receives events again',
      () => bob.poll(poll.id)?.status == PollStatus.revealed,
    );
  }, skip: _skip);

  test(
    'saved polls: timer, order, edit and delete reach the host\'s other tab',
    () async {
      final host = Device('drafts.host');
      addTearDown(host.dispose);
      final room = await host.live.createRoom('Drafts room', '');
      final tab = Device('drafts.host');
      addTearDown(tab.dispose);
      await tab.live.restoreHostedRooms();
      tab.read(currentRoomIdProvider.notifier).set(room.id);
      await until(
        'second tab connected',
        () => tab.read(liveLinkProvider) == LiveLink.connected,
      );

      Future<Poll> save(String q, {int? seconds}) => host.live.saveDraft(
        roomId: room.id,
        question: q,
        options: ['Yes', 'No'],
        durationSeconds: seconds,
      );
      List<String> order(Device d) => [
        for (final p in d.read(savedPollsProvider(room.id))) p.question,
      ];
      final first = await save('One');
      final second = await save('Two', seconds: 90);
      final third = await save('Three');
      expect(second.timer!.durationMs, 90000);
      expect(order(host), ['One', 'Two', 'Three']);

      await host.live.reorderDrafts(room.id, [third.id, second.id, first.id]);
      expect(order(host), ['Three', 'Two', 'One']);
      await until(
        'other tab has the order',
        () => order(tab).join() == 'ThreeTwoOne',
      );

      await host.live.updateDraft(
        host.poll(second.id)!,
        question: 'Two, rated',
        options: const [],
        kind: PollKind.rating,
        ratingMin: 0,
        ratingMax: 3,
        durationSeconds: 45,
      );
      await host.live.deleteDraft(host.poll(third.id)!);
      await until(
        'other tab has the edit and the delete',
        () => order(tab).join(',') == 'Two, rated,One',
      );
      expect(tab.poll(second.id)!.kind, PollKind.rating);

      final started = await host.live.startDraft(host.poll(second.id)!);
      expect(started.timer!.durationMs, 45000);
      expect(started.timer!.endsAt, isNotNull);
    },
    skip: _skip,
  );
}
