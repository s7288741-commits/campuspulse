import 'dart:async';

import 'package:campuspulse_client/campuspulse_client.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

import '../core/config/app_config.dart';
import '../core/validation/validators.dart';
import '../data/backend/credential_store.dart';
import '../data/backend/tab_store.dart';
import '../core/router/routes.dart';
import '../data/backend/live_mappers.dart';
import '../data/models.dart';
import '../domain/analytics.dart';
import 'actions.dart';
import 'qa_providers.dart';
import 'session_providers.dart';

/// A failed server call, with a message that is safe to show as is.
class LiveError implements Exception {
  const LiveError(this.message, [this.code]);

  /// Null for network and unexpected failures.
  final api.CampusPulseErrorCode? code;
  final String message;

  static const network = LiveError(
    'Can\u2019t reach the CampusPulse server. Check your connection and '
    'try again.',
  );

  factory LiveError.from(api.CampusPulseException e) =>
      LiveError(_messages[e.code] ?? e.message, e.code);

  static const _messages = {
    api.CampusPulseErrorCode.roomNotFound:
        'We couldn\u2019t find that room. Check the code and try again.',
    api.CampusPulseErrorCode.roomEnded: 'This room has ended.',
    api.CampusPulseErrorCode.nicknameTaken: 'Name taken, try another.',
    api.CampusPulseErrorCode.roomLocked:
        'This room is locked. Ask the host to unlock it.',
    api.CampusPulseErrorCode.participantRemoved:
        'The host removed you from this room.',
    api.CampusPulseErrorCode.participantNotFound:
        'That person is no longer in this room.',
    api.CampusPulseErrorCode.unauthorized:
        'Your session for this room has expired. Join again with the code.',
    api.CampusPulseErrorCode.forbidden: 'You can\u2019t do that in this room.',
    api.CampusPulseErrorCode.votingClosed:
        'Voting has closed, so your answer wasn\u2019t counted.',
    api.CampusPulseErrorCode.votingPaused:
        'The host paused the timer. You can vote when it resumes.',
    api.CampusPulseErrorCode.alreadyVoted:
        'You\u2019ve already voted in this poll.',
    api.CampusPulseErrorCode.duplicateQuestion:
        'Someone already asked that. Upvote it instead.',
    api.CampusPulseErrorCode.tooManyPending:
        'You have 3 questions waiting for the host. Ask more once they\u2019re '
        'answered.',
    api.CampusPulseErrorCode.alreadyUpvoted: 'You already upvoted that.',
    api.CampusPulseErrorCode.ownQuestion:
        'You can\u2019t upvote your own question.',
    api.CampusPulseErrorCode.pinLimitReached:
        'You can pin up to 3 questions. Unpin one first.',
    api.CampusPulseErrorCode.invalidModeration:
        'That change isn\u2019t allowed for this question right now.',
    api.CampusPulseErrorCode.invalidPollTransition:
        'That poll has already moved on.',
    api.CampusPulseErrorCode.noNextPoll:
        'There is no saved poll left. Create a new one.',
  };

  @override
  String toString() => 'LiveError(${code?.name ?? 'network'})';
}

class _Access {
  const _Access(this.code, this.token, this.role);
  final String code;
  final String token;
  final api.ViewerRole role;
}

/// The app's connection to the CampusPulse server (live mode only).
///
/// It mirrors what the server sends into the same providers the screens
/// already read, so each screen works the same with mock or live data.
/// One room stream is open at a time: the room in [currentRoomIdProvider].
/// The server is always the authority; this class never decides an
/// outcome itself, it only shows what the server said.
class LiveSession {
  /// [client] is for tests (a plain client without the Flutter
  /// connectivity plugin); the app uses the default.
  LiveSession(
    this._ref, {
    api.Client? client,
    CredentialStore? store,
    TabStore? tab,
  }) : _store = store ?? CredentialStore(),
       _tab = tab ?? TabStore(),
       client =
           client ??
           (api.Client(AppConfig.serverUrl)
             ..connectivityMonitor = FlutterConnectivityMonitor());

  final Ref _ref;
  final api.Client client;
  final CredentialStore _store;
  final TabStore _tab;
  final Map<String, _Access> _access = {};
  final Set<String> _myUpvotes = {};
  final Set<String> _endedRooms = {};

  StreamSubscription<api.RoomEvent>? _sub;
  String? _streamRoomId;
  Timer? _retry;
  int _attempt = 0;
  bool _disposed = false;

  // ------------------------------------------------------------ helpers --

  Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on api.CampusPulseException catch (e) {
      throw LiveError.from(e);
    } catch (_) {
      throw LiveError.network;
    }
  }

  _Access _need(String roomId) {
    final a = _access[roomId];
    if (a == null) {
      throw LiveError.from(
        api.CampusPulseException(
          code: api.CampusPulseErrorCode.unauthorized,
          message: 'No session for this room on this device.',
        ),
      );
    }
    return a;
  }

  int _int(String id) => int.parse(id);

  bool isHost(String roomId) => _access[roomId]?.role == api.ViewerRole.host;

  // ------------------------------------------------------- host: rooms --

  /// Creates a room; this device becomes its host.
  Future<Room> createRoom(String name, String description) async {
    final created = await _call(
      () => client.room.createRoom(
        Validators.normalize(name),
        description: description.trim().isEmpty
            ? null
            : Validators.normalize(description),
      ),
    );
    final info = created.state.room;
    await _store.saveHosted(
      HostedRoomCredential(roomCode: info.roomCode, token: created.hostToken),
    );
    final roomId = LiveMappers.id(info.roomId);
    _access[roomId] = _Access(
      info.roomCode,
      created.hostToken,
      api.ViewerRole.host,
    );
    _ref.read(hostedRoomIdsProvider.notifier).add(roomId);
    _applyState(created.state);
    return _ref.read(roomsProvider.notifier).byId(roomId)!;
  }

  Future<void>? _restoring;

  /// Loads every room this device hosts (after a reload). Rooms the server
  /// no longer accepts the token for are forgotten. Callers at the same
  /// time share one run.
  Future<void> restoreHostedRooms() =>
      _restoring ??= _restoreHosted().whenComplete(() => _restoring = null);

  Future<void> _restoreHosted() async {
    final saved = await _store.hostedRooms();
    // Asked all at once: one after the other made a host with several
    // rooms wait for each of them.
    final states = await Future.wait([
      for (final c in saved)
        () async {
          try {
            return await _call(
              () => client.room.getRoomState(c.roomCode, c.token),
            );
          } on LiveError catch (e) {
            if (e.code == api.CampusPulseErrorCode.unauthorized ||
                e.code == api.CampusPulseErrorCode.roomNotFound) {
              await _store.forgetHosted(c.roomCode);
            }
            // Network trouble: keep the credential, try on the next visit.
            return null;
          }
        }(),
    ]);
    if (_disposed) return;
    // Oldest first, so the newest room ends up on top of the list.
    for (var i = saved.length - 1; i >= 0; i--) {
      final state = states[i];
      if (state == null) continue;
      final c = saved[i];
      final roomId = LiveMappers.id(state.room.roomId);
      // A room joined as a participant in this tab stays that way.
      if (_access[roomId]?.role == api.ViewerRole.participant) continue;
      _access[roomId] = _Access(c.roomCode, c.token, api.ViewerRole.host);
      _ref.read(hostedRoomIdsProvider.notifier).add(roomId);
      _applyState(state);
      // The host may already be looking at this room.
      if (_ref.read(currentRoomIdProvider) == roomId) follow(roomId);
    }
  }

  // ----------------------------------------------- after a page reload --

  /// The page was reloaded at [path] (a host or participant screen): signs
  /// this tab back in with the key saved on this device, and returns the
  /// path to show. The server decides whether the key still works.
  ///
  /// Null: there is nothing to come back to (join or host start page).
  /// Throws [LiveError] when the server could not be asked, or when the
  /// host has removed this participant.
  Future<String?> resumeAt(String path) =>
      path.startsWith('/host/') ? _resumeHost(path) : _resumeParticipant(path);

  Future<String?> _resumeHost(String path) async {
    final saved = await _store.hostedRooms();
    await restoreHostedRooms();
    final hosted = _ref.read(hostedRoomIdsProvider);
    // Nothing came back although keys are kept: the server is unreachable.
    if (hosted.isEmpty &&
        saved.isNotEmpty &&
        (await _store.hostedRooms()).isNotEmpty) {
      throw LiveError.network;
    }
    if (saved.isEmpty) return null;
    _ref.read(roleProvider.notifier).set(UserRole.host);
    final roomId = RegExp(r'^/host/room/(\d+)').firstMatch(path)?.group(1);
    if (roomId != null && !hosted.contains(roomId)) return AppRoutes.hostHome;
    if (roomId != null) _ref.read(currentRoomIdProvider.notifier).set(roomId);
    return path;
  }

  Future<String?> _resumeParticipant(String path) async {
    // This tab's own participant first: two tabs of one browser can be two
    // people. Otherwise the room joined last on this device.
    final saved = _tab.read() ?? await _store.lastJoined();
    if (saved == null) return null;
    final api.RoomState state;
    try {
      state = await _call(
        () => client.room.getRoomState(saved.roomCode, saved.token),
      );
    } on LiveError catch (e) {
      if (e.code == null || e.code == api.CampusPulseErrorCode.rateLimited) {
        rethrow;
      }
      _tab.write(null);
      await _forgetJoined(saved.roomCode, saved.token);
      if (e.code == api.CampusPulseErrorCode.participantRemoved) rethrow;
      return null;
    }
    final roomId = _enterAsParticipant(
      state,
      saved.roomCode,
      saved.token,
      saved.participantId,
      saved.nickname,
    );
    if (state.room.status == api.RoomStatus.ended) {
      return AppRoutes.participantCompleted(roomId);
    }
    final pollId = RegExp(r'^/participant/poll/(\d+)')
        .firstMatch(path)
        ?.group(1);
    final known = pollId != null
        ? _ref.read(pollsProvider.notifier).byId(pollId)?.roomId == roomId
        : path == AppRoutes.participantQa(roomId) ||
              path == AppRoutes.participantLeaderboard(roomId);
    return known ? path : AppRoutes.participantWaiting(roomId);
  }

  /// Forgets a room's saved key, unless another tab has since joined the
  /// same room and saved a newer one.
  Future<void> _forgetJoined(String code, String token) async {
    if ((await _store.joined(code))?.token == token) {
      await _store.forgetJoined(code);
    }
  }

  // ------------------------------------------------ participant: rooms --

  /// Looks a room up by code without joining (shows its name first).
  Future<Room> previewRoom(String code) async {
    final info = await _call(() => client.room.previewRoom(code));
    final room = LiveMappers.room(info);
    _ref.read(roomsProvider.notifier).upsert(room);
    return room;
  }

  /// Rejoins with a token saved on this device, if there is one.
  /// Returns the room id, or null when there is nothing to resume.
  Future<String?> resume(String code) async {
    final saved = await _store.joined(code.trim().toUpperCase());
    if (saved == null) return null;
    try {
      final state = await _call(
        () => client.room.getRoomState(saved.roomCode, saved.token),
      );
      if (state.room.status == api.RoomStatus.ended) return null;
      return _enterAsParticipant(
        state,
        saved.roomCode,
        saved.token,
        saved.participantId,
        saved.nickname,
      );
    } on LiveError catch (e) {
      if (e.code != null) await _store.forgetJoined(saved.roomCode);
      return null;
    }
  }

  Future<String> joinRoom(String code, String nickname) async {
    final joined = await _call(
      () => client.room.joinRoom(code, Validators.normalize(nickname)),
    );
    final info = joined.state.room;
    final me = joined.state.participants
        .where((p) => p.participantId == joined.participantId)
        .firstOrNull;
    await _store.saveJoined(
      JoinedRoomCredential(
        roomCode: info.roomCode,
        token: joined.participantToken,
        participantId: joined.participantId,
        nickname: me?.nickname ?? nickname,
      ),
    );
    return _enterAsParticipant(
      joined.state,
      info.roomCode,
      joined.participantToken,
      joined.participantId,
      me?.nickname ?? nickname,
    );
  }

  String _enterAsParticipant(
    api.RoomState state,
    String code,
    String token,
    int participantId,
    String nickname,
  ) {
    final roomId = LiveMappers.id(state.room.roomId);
    _access[roomId] = _Access(code, token, api.ViewerRole.participant);
    _tab.write(
      JoinedRoomCredential(
        roomCode: code,
        token: token,
        participantId: participantId,
        nickname: nickname,
      ),
    );
    // Whatever ended this device's last visit no longer applies.
    _ref.read(removedRoomsProvider.notifier).remove(roomId);
    _ref.read(expiredRoomsProvider.notifier).remove(roomId);
    // A stream opened with an earlier key would speak for the old person.
    if (_streamRoomId == roomId) _disconnect();
    _myUpvotes.clear();
    _ref.read(submittedVotesProvider.notifier).clear();
    _applyState(state);
    _ref
        .read(currentParticipantIdProvider.notifier)
        .set(LiveMappers.id(participantId));
    _ref.read(nicknameProvider.notifier).set(nickname);
    _ref.read(currentRoomIdProvider.notifier).set(roomId);
    _ref.read(roleProvider.notifier).set(UserRole.participant);
    // The current room may not have changed (rejoining the same one), so
    // its listener would not open the stream.
    follow(roomId);
    return roomId;
  }

  /// Leaving only forgets the room on this device (the server keeps the
  /// person in the room's history; there is no "leave" endpoint).
  Future<void> leave(String roomId) async {
    final a = _access.remove(roomId);
    if (_streamRoomId == roomId) _disconnect();
    _tab.write(null);
    if (a != null) await _forgetJoined(a.code, a.token);
  }

  // -------------------------------------------------------------- polls --

  Future<Poll> launchPoll({
    required String roomId,
    required String question,
    required List<String> options,
    int? durationSeconds,
    PollKind kind = PollKind.choice,
    int? correctOption,
    int? ratingMin,
    int? ratingMax,
  }) async {
    final a = _need(roomId);
    final info = await _call(
      () => client.poll.launchPoll(
        a.code,
        a.token,
        Validators.normalize(question),
        [for (final o in options) Validators.normalize(o)],
        durationSeconds: durationSeconds,
        kind: LiveMappers.apiKind(kind),
        correctOption: correctOption,
        ratingMin: ratingMin,
        ratingMax: ratingMax,
      ),
    );
    final poll = _upsertPoll(_int(roomId), info, totalVotes: 0);
    _markRoomLive(roomId);
    _ref.read(currentPollIdProvider.notifier).set(poll.id);
    return poll;
  }

  /// Saves a poll for later: a draft only the host sees, started later
  /// with [startNextPoll].
  Future<Poll> saveDraft({
    required String roomId,
    required String question,
    required List<String> options,
    PollKind kind = PollKind.choice,
    int? correctOption,
    int? ratingMin,
    int? ratingMax,
    int? durationSeconds,
  }) async {
    final a = _need(roomId);
    final info = await _call(
      () => client.poll.createPoll(
        a.code,
        a.token,
        Validators.normalize(question),
        [for (final o in options) Validators.normalize(o)],
        kind: LiveMappers.apiKind(kind),
        correctOption: correctOption,
        ratingMin: ratingMin,
        ratingMax: ratingMax,
        durationSeconds: durationSeconds,
      ),
    );
    return _upsertPoll(_int(roomId), info, totalVotes: 0);
  }

  /// Rewrites a saved draft; it keeps its place in the queue.
  Future<Poll> updateDraft(
    Poll draft, {
    required String question,
    required List<String> options,
    PollKind kind = PollKind.choice,
    int? correctOption,
    int? ratingMin,
    int? ratingMax,
    int? durationSeconds,
  }) async {
    final a = _need(draft.roomId);
    final info = await _call(
      () => client.poll.updateDraftPoll(
        a.code,
        a.token,
        _int(draft.id),
        Validators.normalize(question),
        [for (final o in options) Validators.normalize(o)],
        kind: LiveMappers.apiKind(kind),
        correctOption: correctOption,
        ratingMin: ratingMin,
        ratingMax: ratingMax,
        durationSeconds: durationSeconds,
      ),
    );
    return _upsertPoll(_int(draft.roomId), info, totalVotes: 0);
  }

  Future<void> deleteDraft(Poll draft) async {
    final a = _need(draft.roomId);
    await _call(
      () => client.poll.deleteDraftPoll(a.code, a.token, _int(draft.id)),
    );
    _ref.read(pollsProvider.notifier).remove(draft.id);
  }

  /// Saves the order of the room's drafts ([pollIds] names all of them).
  Future<void> reorderDrafts(String roomId, List<String> pollIds) async {
    final a = _need(roomId);
    final moved = await _call(
      () => client.poll.reorderDraftPolls(a.code, a.token, [
        for (final id in pollIds) _int(id),
      ]),
    );
    for (final info in moved) {
      _upsertPoll(_int(roomId), info, totalVotes: 0);
    }
  }

  /// Starts one saved draft now (the poll still running, if any, closes).
  Future<Poll> startDraft(Poll draft) async {
    final a = _need(draft.roomId);
    final info = await _call(
      () => client.poll.startPoll(a.code, a.token, _int(draft.id)),
    );
    final poll = _upsertPoll(_int(draft.roomId), info);
    _markRoomLive(draft.roomId);
    _ref.read(currentPollIdProvider.notifier).set(poll.id);
    return poll;
  }

  /// Starts the first saved draft in the queue after [after]. The server closes the
  /// poll still running, if any. Safe to repeat: a second click gets the
  /// poll the first one started.
  Future<Poll> startNextPoll(Poll after) async {
    final a = _need(after.roomId);
    final info = await _call(
      () => client.poll.startNextPoll(a.code, a.token, _int(after.id)),
    );
    final poll = _upsertPoll(_int(after.roomId), info);
    _markRoomLive(after.roomId);
    _ref.read(currentPollIdProvider.notifier).set(poll.id);
    return poll;
  }

  Future<void> endPoll(Poll poll) => _pollChange(
    poll,
    (a) => client.poll.endPoll(a.code, a.token, _int(poll.id)),
  );

  Future<void> pauseTimer(Poll poll) => _pollChange(
    poll,
    (a) => client.poll.pauseTimer(a.code, a.token, _int(poll.id)),
  );

  Future<void> resumeTimer(Poll poll) => _pollChange(
    poll,
    (a) => client.poll.resumeTimer(a.code, a.token, _int(poll.id)),
  );

  Future<void> startTimer(Poll poll, int seconds) => _pollChange(
    poll,
    (a) => client.poll.startTimer(a.code, a.token, _int(poll.id), seconds),
  );

  Future<void> _pollChange(
    Poll poll,
    Future<api.PollInfo> Function(_Access a) request,
  ) async {
    final a = _need(poll.roomId);
    final info = await _call(() => request(a));
    _upsertPoll(_int(poll.roomId), info);
  }

  Future<void> revealResults(Poll poll) async {
    final a = _need(poll.roomId);
    final results = await _call(
      () => client.poll.revealResults(a.code, a.token, _int(poll.id)),
    );
    _applyResults(poll.id, results, status: PollStatus.revealed);
  }

  /// One vote (choice, rating, quiz); the server decides whether it counts.
  Future<VoteResult> submitVote(Poll poll, String optionId) => _answer(
    poll,
    optionId,
    (a) =>
        client.poll.submitVote(a.code, a.token, _int(poll.id), _int(optionId)),
  );

  /// One or more options of a multiChoice poll.
  Future<VoteResult> submitChoices(Poll poll, List<String> optionIds) =>
      _answer(
        poll,
        optionIds.join(','),
        (a) => client.poll.submitChoices(a.code, a.token, _int(poll.id), [
          for (final o in optionIds) _int(o),
        ]),
      );

  /// A short text answer to a word-cloud poll. Bad input (too long,
  /// empty) is a [LiveError] with the server's message.
  Future<VoteResult> submitText(Poll poll, String text) => _answer(
    poll,
    Validators.normalize(text),
    (a) => client.poll.submitText(
      a.code,
      a.token,
      _int(poll.id),
      Validators.normalize(text),
    ),
  );

  /// [stored] is what this device remembers as its answer: an option id,
  /// option ids joined by commas, or the text.
  Future<VoteResult> _answer(
    Poll poll,
    String stored,
    Future<api.VoteReceipt> Function(_Access a) request,
  ) async {
    final a = _need(poll.roomId);
    try {
      final receipt = await _call(() => request(a));
      _ref.read(submittedVotesProvider.notifier).submit(poll.id, stored);
      _raiseTotal(poll.id, receipt.totalVotes);
      return VoteResult.accepted;
    } on LiveError catch (e) {
      return switch (e.code) {
        api.CampusPulseErrorCode.votingClosed ||
        api.CampusPulseErrorCode.pollNotActive => VoteResult.closed,
        api.CampusPulseErrorCode.votingPaused => VoteResult.paused,
        api.CampusPulseErrorCode.alreadyVoted => VoteResult.alreadyVoted,
        api.CampusPulseErrorCode.invalidOption => VoteResult.invalidOption,
        _ => throw e,
      };
    }
  }

  /// The room's quiz leaderboard, computed by the server from stored
  /// points (revealed quizzes only).
  Future<api.Leaderboard> leaderboard(String roomId) {
    final a = _need(roomId);
    return _call(() => client.quiz.getLeaderboard(a.code, a.token));
  }

  /// Host: session analytics counted by the server from stored rows.
  /// Polls come back in start order, mapped onto the polls this device
  /// already knows (question, options, kind), with the server's counts.
  Future<SessionAnalytics> analytics(String roomId) async {
    final a = _need(roomId);
    final r = await _call(() => client.report.getAnalytics(a.code, a.token));
    final known = {
      for (final p in _ref.read(pollsProvider))
        if (p.roomId == roomId) p.id: p,
    };
    return analyticsFromServer(
      joined: r.joined,
      answeredAtLeastOne: r.answeredAtLeastOne,
      answersPerPerson: r.answersPerPerson,
      polls: [
        for (final p in r.polls)
          (
            poll:
                known[LiveMappers.id(p.pollId)] ??
                Poll(
                  id: LiveMappers.id(p.pollId),
                  roomId: roomId,
                  question: p.question,
                  options: const [],
                  status: LiveMappers.pollStatus(p.status),
                  createdAt: p.startedAt ?? DateTime.now(),
                  kind: LiveMappers.kind(p.kind),
                ),
            answered: p.answered,
            eligible: p.eligible,
          ),
      ],
    );
  }

  /// Host: every answer in the room as a CSV file built by the server.
  Future<api.CsvFile> exportAnswers(String roomId) {
    final a = _need(roomId);
    return _call(() => client.report.exportAnswersCsv(a.code, a.token));
  }

  /// Host: lock (no new joins) or unlock the room.
  Future<void> setRoomLock(String roomId, {required bool locked}) async {
    final a = _need(roomId);
    final info = await _call(
      () => client.room.setRoomLock(a.code, a.token, locked),
    );
    _upsertRoom(info);
  }

  /// Host: remove a participant from the room (server-enforced).
  Future<void> removeParticipant(String roomId, String participantId) async {
    final a = _need(roomId);
    final state = await _call(
      () => client.room.removeParticipant(a.code, a.token, _int(participantId)),
    );
    _applyState(state);
  }

  Future<void> endRoom(String roomId) async {
    final a = _need(roomId);
    final state = await _call(() => client.room.endRoom(a.code, a.token));
    _applyState(state);
  }

  // ---------------------------------------------------------------- Q&A --

  Future<QuestionSubmitResult> submitQuestion(
    String roomId,
    String text,
  ) async {
    final a = _need(roomId);
    try {
      final q = await _call(
        () => client.qa.submitQuestion(
          a.code,
          a.token,
          Validators.normalize(text),
        ),
      );
      _upsertQuestion(_int(roomId), q);
      return QuestionSubmitResult.accepted;
    } on LiveError catch (e) {
      return switch (e.code) {
        api.CampusPulseErrorCode.invalidInput => QuestionSubmitResult.invalid,
        api.CampusPulseErrorCode.duplicateQuestion =>
          QuestionSubmitResult.duplicate,
        api.CampusPulseErrorCode.tooManyPending =>
          QuestionSubmitResult.tooManyPending,
        _ => throw e,
      };
    }
  }

  Future<void> upvoteQuestion(Question question) async {
    final a = _need(question.roomId);
    final q = await _call(
      () => client.qa.upvoteQuestion(a.code, a.token, _int(question.id)),
    );
    _myUpvotes.add(question.id);
    _upsertQuestion(_int(question.roomId), q);
  }

  Future<void> moderateQuestion(
    Question question,
    ModerationAction action,
  ) async {
    final a = _need(question.roomId);
    final serverAction = switch (action) {
      ModerationAction.approve => api.QuestionAction.approve,
      ModerationAction.reject => api.QuestionAction.reject,
      ModerationAction.hide => api.QuestionAction.hideQuestion,
      ModerationAction.answer => api.QuestionAction.answer,
      ModerationAction.pin =>
        question.pinned ? api.QuestionAction.unpin : api.QuestionAction.pin,
    };
    final q = await _call(
      () => client.qa.moderateQuestion(
        a.code,
        a.token,
        _int(question.id),
        serverAction,
      ),
    );
    _upsertQuestion(_int(question.roomId), q);
  }

  // ------------------------------------------------------------- stream --

  /// Opens the stream of [roomId] (closing any other), or closes it when
  /// [roomId] is null or not a room this device holds a token for.
  void follow(String? roomId) {
    if (roomId == _streamRoomId && (_sub != null || _retry != null)) return;
    _disconnect();
    if (roomId == null || !_access.containsKey(roomId)) return;
    _streamRoomId = roomId;
    _attempt = 0;
    _open();
  }

  void _open() {
    final roomId = _streamRoomId;
    final a = roomId == null ? null : _access[roomId];
    if (a == null || _disposed) return;
    _ref.read(liveLinkProvider.notifier).set(LiveLink.connecting);
    _sub = client.room
        .streamRoom(a.code, a.token)
        .listen(
          _onEvent,
          onError: (Object e) => _onClosed(roomId!, e),
          onDone: () => _onClosed(roomId!, null),
          cancelOnError: true,
        );
  }

  void _onClosed(String roomId, Object? error) {
    _sub = null;
    if (_disposed || _streamRoomId != roomId) return;
    _ref.read(liveLinkProvider.notifier).set(LiveLink.offline);
    if (_endedRooms.contains(roomId)) return; // closed for good
    if (error is api.CampusPulseException &&
        (error.code == api.CampusPulseErrorCode.unauthorized ||
            error.code == api.CampusPulseErrorCode.roomNotFound ||
            error.code == api.CampusPulseErrorCode.participantRemoved)) {
      if (error.code == api.CampusPulseErrorCode.participantRemoved) {
        _markRemoved(roomId);
      } else {
        _ref.read(expiredRoomsProvider.notifier).add(roomId);
      }
      return; // the credential is no longer valid: do not retry
    }
    if (_ref.read(removedRoomsProvider).contains(roomId)) return;
    // Back off 1, 2, 4, 8 then every 10 seconds. The next snapshot
    // replaces anything missed while disconnected.
    final seconds = _attempt >= 4 ? 10 : 1 << _attempt;
    _attempt++;
    _retry = Timer(Duration(seconds: seconds), () {
      _retry = null;
      _open();
    });
  }

  void _disconnect() {
    _retry?.cancel();
    _retry = null;
    unawaited(_sub?.cancel());
    _sub = null;
    _streamRoomId = null;
    if (!_disposed) _ref.read(liveLinkProvider.notifier).set(LiveLink.offline);
  }

  void dispose() {
    _disposed = true;
    _retry?.cancel();
    unawaited(_sub?.cancel());
    client.close();
  }

  void _onEvent(api.RoomEvent e) {
    if (_disposed) return;
    final roomId = e.roomId;
    final rid = LiveMappers.id(roomId);
    switch (e.type) {
      case api.RoomEventType.snapshot:
        _attempt = 0;
        _ref.read(liveLinkProvider.notifier).set(LiveLink.connected);
        if (e.state != null) _applyState(e.state!);
      case api.RoomEventType.participantJoined:
        if (e.participant != null) {
          _ref
              .read(participantsProvider.notifier)
              .upsert(LiveMappers.participant(roomId, e.participant!));
        }
      case api.RoomEventType.pollCreated ||
          api.RoomEventType.pollClosed ||
          api.RoomEventType.pollTimerChanged:
        if (e.poll != null) _upsertPoll(roomId, e.poll!);
      case api.RoomEventType.pollDeleted:
        if (e.pollId != null) {
          _ref.read(pollsProvider.notifier).remove(LiveMappers.id(e.pollId!));
        }
      case api.RoomEventType.pollStarted:
        if (e.poll != null) {
          _upsertPoll(roomId, e.poll!, totalVotes: e.totalVotes ?? 0);
          _markRoomLive(rid);
        }
      case api.RoomEventType.voteCountChanged:
        final pollId = e.pollId;
        if (pollId == null) break;
        if (e.results != null) {
          _applyResults(LiveMappers.id(pollId), e.results!);
        } else {
          _raiseTotal(LiveMappers.id(pollId), e.totalVotes ?? 0);
        }
      case api.RoomEventType.resultsRevealed:
        if (e.poll != null) {
          _upsertPoll(roomId, e.poll!, results: e.results);
        }
      case api.RoomEventType.questionSubmitted ||
          api.RoomEventType.questionChanged:
        if (e.question != null) _upsertQuestion(roomId, e.question!);
      case api.RoomEventType.questionRemoved:
        if (e.questionId != null) {
          _ref
              .read(questionsProvider.notifier)
              .remove(LiveMappers.id(e.questionId!));
        }
      case api.RoomEventType.roomEnded:
        _endedRooms.add(rid);
        if (e.room != null) _upsertRoom(e.room!);
      case api.RoomEventType.participantRemoved:
        final gone = e.participant;
        if (gone == null) break;
        final goneId = LiveMappers.id(gone.participantId);
        _ref.read(participantsProvider.notifier).remove(goneId);
        if (_access[rid]?.role == api.ViewerRole.participant &&
            _ref.read(currentParticipantIdProvider) == goneId) {
          _markRemoved(rid);
        }
      case api.RoomEventType.roomUpdated:
        if (e.room != null) _upsertRoom(e.room!);
    }
  }

  /// The host removed this device's participant: forget the credential
  /// (it no longer works) and stop following the room.
  void _markRemoved(String roomId) {
    _ref.read(removedRoomsProvider.notifier).add(roomId);
    final a = _access.remove(roomId);
    if (_streamRoomId == roomId) _disconnect();
    _tab.write(null);
    if (a != null) unawaited(_forgetJoined(a.code, a.token));
  }

  // ------------------------------------------------- applying server data --

  void _applyState(api.RoomState s) {
    final roomId = s.room.roomId;
    final rid = LiveMappers.id(roomId);
    if (s.room.status == api.RoomStatus.ended) _endedRooms.add(rid);
    _ref
        .read(roomsProvider.notifier)
        .upsert(
          LiveMappers.room(s.room, participantCount: s.participants.length),
        );
    _ref.read(participantsProvider.notifier).replaceRoom(rid, [
      for (final p in s.participants) LiveMappers.participant(roomId, p),
    ]);

    final current = s.currentPoll;
    final allPolls = s.polls;
    if (allPolls != null) {
      // Host: every poll, oldest first from the server; the app lists the
      // newest first. Counts this device already has are kept.
      final known = {
        for (final p in _ref.read(pollsProvider))
          if (p.roomId == rid) p.id: p,
      };
      final mapped = [
        for (final info in allPolls.reversed)
          LiveMappers.merge(
            known[LiveMappers.id(info.pollId)],
            LiveMappers.poll(
              roomId,
              info,
              results: info.pollId == current?.pollId
                  ? s.currentPollResults
                  : null,
              totalVotes: info.pollId == current?.pollId
                  ? s.currentPollTotalVotes
                  : null,
            ),
            hasCounts: info.pollId == current?.pollId,
          ),
      ];
      _ref.read(pollsProvider.notifier).replaceRoom(rid, mapped);
      unawaited(_loadPastResults(rid, s.room.roomCode, allPolls, current));
    } else if (current != null) {
      _upsertPoll(
        roomId,
        current,
        results: s.currentPollResults,
        totalVotes: s.currentPollTotalVotes,
      );
    }
    if (current != null) {
      _ref
          .read(currentPollIdProvider.notifier)
          .set(LiveMappers.id(current.pollId));
      final optionId = s.viewerVoteOptionId;
      final picked = s.viewerVoteOptionIds;
      final stored = optionId != null
          ? LiveMappers.id(optionId)
          : picked != null
          ? picked.map(LiveMappers.id).join(',')
          : s.viewerVoteText;
      if (s.viewerAnswered && stored != null) {
        _ref
            .read(submittedVotesProvider.notifier)
            .submit(LiveMappers.id(current.pollId), stored);
      }
    }

    for (final q in s.questions) {
      if (q.viewerUpvoted ?? false) {
        _myUpvotes.add(LiveMappers.id(q.questionId));
      }
    }
    _ref.read(questionsProvider.notifier).replaceRoom(rid, [
      for (final q in s.questions)
        LiveMappers.question(
          roomId,
          q,
          knownUpvoted: _myUpvotes.contains(LiveMappers.id(q.questionId)),
        ),
    ]);
  }

  /// Host after a reload: counts of the earlier polls (the snapshot only
  /// carries the current poll's counts).
  Future<void> _loadPastResults(
    String rid,
    String code,
    List<api.PollInfo> polls,
    api.PollInfo? current,
  ) async {
    final a = _access[rid];
    if (a == null || a.role != api.ViewerRole.host) return;
    for (final info in polls) {
      if (info.status == api.PollStatus.draft) continue;
      if (info.pollId == current?.pollId) continue;
      try {
        final results = await _call(
          () => client.poll.getPollResults(code, a.token, info.pollId),
        );
        _applyResults(LiveMappers.id(info.pollId), results);
      } on LiveError {
        // Leave that poll's counts as they are; the next snapshot retries.
      }
    }
  }

  void _upsertRoom(api.RoomInfo info) {
    final rid = LiveMappers.id(info.roomId);
    final known = _ref.read(roomsProvider.notifier).byId(rid);
    final people = _ref.read(participantsForRoomProvider(rid)).length;
    _ref
        .read(roomsProvider.notifier)
        .upsert(
          LiveMappers.room(
            info,
            participantCount: known?.participantCount ?? people,
          ),
        );
  }

  void _markRoomLive(String roomId) {
    final room = _ref.read(roomsProvider.notifier).byId(roomId);
    if (room != null && room.status == RoomStatus.waiting) {
      _ref.read(roomsProvider.notifier).setStatus(roomId, RoomStatus.live);
    }
  }

  Poll _upsertPoll(
    int roomId,
    api.PollInfo info, {
    api.PollResults? results,
    int? totalVotes,
  }) {
    final timer = info.timer;
    if (timer != null) {
      _ref.read(serverClockProvider.notifier).sync(timer.serverNow);
    }
    final polls = _ref.read(pollsProvider.notifier);
    final merged = LiveMappers.merge(
      polls.byId(LiveMappers.id(info.pollId)),
      LiveMappers.poll(roomId, info, results: results, totalVotes: totalVotes),
      hasCounts: results != null,
    );
    polls.upsert(merged);
    return merged;
  }

  /// Per-option counts the viewer may see. Older counts (out-of-order
  /// events) never replace newer ones.
  void _applyResults(
    String pollId,
    api.PollResults results, {
    PollStatus? status,
  }) {
    final polls = _ref.read(pollsProvider.notifier);
    final known = polls.byId(pollId);
    if (known == null) return;
    if (results.totalVotes < known.totalVotes && status == null) return;
    final counts = {
      for (final o in results.options) LiveMappers.id(o.optionId): o.votes,
    };
    polls.upsert(
      known.copyWith(
        status: status,
        reportedTotal: results.totalVotes,
        average: results.average,
        words: LiveMappers.words(results),
        options: [
          for (final o in known.options)
            o.copyWith(votes: counts[o.id] ?? o.votes),
        ],
      ),
    );
  }

  void _raiseTotal(String pollId, int total) {
    final polls = _ref.read(pollsProvider.notifier);
    final known = polls.byId(pollId);
    if (known == null || total <= known.totalVotes) return;
    polls.upsert(known.copyWith(reportedTotal: total));
  }

  void _upsertQuestion(int roomId, api.QuestionInfo q) {
    final id = LiveMappers.id(q.questionId);
    if (q.viewerUpvoted ?? false) _myUpvotes.add(id);
    _ref
        .read(questionsProvider.notifier)
        .upsert(
          LiveMappers.question(
            roomId,
            q,
            knownUpvoted: _myUpvotes.contains(id),
          ),
        );
  }
}

/// The live connection. Read it only when [AppConfig.isLive] is true.
final liveSessionProvider = Provider<LiveSession>(startLiveSession);

/// Builds a [LiveSession] and wires it to the app state. Tests pass their
/// own [client] through `liveSessionProvider.overrideWith`.
LiveSession startLiveSession(
  Ref ref, {
  api.Client? client,
  CredentialStore? store,
  TabStore? tab,
}) {
  final session = LiveSession(ref, client: client, store: store, tab: tab);
  ref.onDispose(session.dispose);
  // Follow whichever room the person is looking at. Not during this
  // build: providers may not change other providers while being built.
  ref.listen<String?>(
    currentRoomIdProvider,
    (_, roomId) => session.follow(roomId),
  );
  Future.microtask(() {
    session.follow(ref.read(currentRoomIdProvider));
    unawaited(session.restoreHostedRooms());
  });
  return session;
}
