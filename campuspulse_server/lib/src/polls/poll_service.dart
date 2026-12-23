import 'package:serverpod/serverpod.dart';

import '../common/errors.dart';
import '../common/room_access.dart';
import '../common/validation.dart';
import '../generated/future_calls.dart';
import '../generated/protocol.dart';
import '../realtime/room_events.dart';
import '../results/results_service.dart';
import 'local_poll_expiry.dart';
import 'poll_shape.dart';
import 'poll_timing.dart';
import 'poll_views.dart';

/// Poll business logic. Endpoints stay thin and call into here.
///
/// Locking: every poll state change locks the room row FOR UPDATE, and every
/// vote locks it FOR SHARE. So a vote never runs at the same time as a
/// start, close, pause or reveal in its room: it sees the state before or
/// after, never half of it.
abstract final class PollService {
  /// Host creates a poll in `draft` state with its options.
  static Future<PollInfo> create(
    Session session,
    String roomCode,
    String hostToken,
    String question,
    List<String> options, {
    PollKind? kind,
    int? correctOption,
    int? ratingMin,
    int? ratingMax,
    int? durationSeconds,
  }) async {
    final room = await Access.host(session, roomCode, hostToken);
    final cleanQuestion = Validate.question(question);
    final shape = PollShape.from(
      kind: kind,
      options: options,
      correctOption: correctOption,
      ratingMin: ratingMin,
      ratingMax: ratingMax,
    );
    final durationMs = PollTiming.durationMs(durationSeconds);

    // Poll and options are saved together or not at all.
    final created = await session.db.transaction((tx) async {
      // FOR SHARE: blocks a concurrent endRoom until we commit, so a poll is
      // never added to a room that is ending at the same moment.
      final current = await _lockRoom(session, room.id!, tx, LockMode.forShare);
      _ensureNotEnded(current);
      final (poll, rows) = await _insertDraft(
        session,
        tx,
        current.id!,
        cleanQuestion,
        shape,
        durationMs: durationMs,
      );
      return PollViews.toInfo(poll, rows);
    });

    await _announceDraft(session, room.id!, created);
    return created;
  }

  /// Host rewrites a saved draft: same input rules as [create], and the
  /// draft keeps its id and its place in the queue. Started polls can never
  /// be edited (people may have answered them).
  static Future<PollInfo> updateDraft(
    Session session,
    String roomCode,
    String hostToken,
    int pollId,
    String question,
    List<String> options, {
    PollKind? kind,
    int? correctOption,
    int? ratingMin,
    int? ratingMax,
    int? durationSeconds,
  }) async {
    final room = await Access.host(session, roomCode, hostToken);
    final cleanQuestion = Validate.question(question);
    final shape = PollShape.from(
      kind: kind,
      options: options,
      correctOption: correctOption,
      ratingMin: ratingMin,
      ratingMax: ratingMax,
    );
    final durationMs = PollTiming.durationMs(durationSeconds);

    final updated = await session.db.transaction((tx) async {
      // FOR UPDATE: a start of the same draft runs before or after, so a
      // poll never changes once it is live.
      final poll = await _draftInTx(session, tx, room.id!, pollId, 'edited');
      final saved = await Poll.db.updateRow(
        session,
        poll.copyWith(
          question: cleanQuestion,
          kind: shape.kind,
          timerDurationMs: durationMs,
        ),
        transaction: tx,
      );
      await PollOption.db.deleteWhere(
        session,
        where: (t) => t.pollId.equals(pollId),
        transaction: tx,
      );
      final rows = await _insertOptions(session, tx, pollId, shape);
      return PollViews.toInfo(saved, rows);
    });
    await _announceDraft(session, room.id!, updated);
    return updated;
  }

  /// Host deletes a saved draft (and its options). Started polls and their
  /// answers can never be deleted this way.
  static Future<void> deleteDraft(
    Session session,
    String roomCode,
    String hostToken,
    int pollId,
  ) async {
    final room = await Access.host(session, roomCode, hostToken);
    await session.db.transaction((tx) async {
      final poll = await _draftInTx(session, tx, room.id!, pollId, 'deleted');
      await Poll.db.deleteRow(session, poll, transaction: tx);
    });
    await RoomEvents.announce(
      session,
      room.id!,
      () async => RoomEvents.toHostOnly(
        RoomEvent(
          type: RoomEventType.pollDeleted,
          roomId: room.id!,
          pollId: pollId,
        ),
      ),
    );
  }

  /// Host puts the saved drafts in the order of [pollIds], which must name
  /// every draft of the room exactly once. Returns them in that order.
  static Future<List<PollInfo>> reorderDrafts(
    Session session,
    String roomCode,
    String hostToken,
    List<int> pollIds,
  ) async {
    final room = await Access.host(session, roomCode, hostToken);
    final moved = await session.db.transaction((tx) async {
      final current = await _lockRoom(
        session,
        room.id!,
        tx,
        LockMode.forUpdate,
      );
      _ensureNotEnded(current);
      final drafts = await Poll.db.find(
        session,
        where: (t) =>
            t.roomId.equals(room.id!) & t.status.equals(PollStatus.draft),
        transaction: tx,
      );
      final byId = {for (final p in drafts) p.id!: p};
      if (pollIds.length != byId.length ||
          pollIds.toSet().length != pollIds.length ||
          !pollIds.every(byId.containsKey)) {
        throw cpError(
          CampusPulseErrorCode.invalidInput,
          'The saved polls have changed. Check the list and try again.',
        );
      }
      final infos = <PollInfo>[];
      for (var i = 0; i < pollIds.length; i++) {
        final row = await Poll.db.updateRow(
          session,
          byId[pollIds[i]]!.copyWith(queuePosition: i + 1),
          transaction: tx,
        );
        infos.add(await _info(session, row, tx, _now()));
      }
      return infos;
    });
    for (final info in moved) {
      await _announceDraft(session, room.id!, info);
    }
    return moved;
  }

  /// Locks the room and returns its poll [pollId], which must be a draft.
  static Future<Poll> _draftInTx(
    Session session,
    Transaction tx,
    int roomId,
    int pollId,
    String action,
  ) async {
    final current = await _lockRoom(session, roomId, tx, LockMode.forUpdate);
    _ensureNotEnded(current);
    final poll = await _pollInRoom(session, pollId, roomId, tx);
    if (poll.status != PollStatus.draft) {
      throw _transition('Only a saved draft can be $action', poll);
    }
    return poll;
  }

  /// Drafts are private to the host.
  static Future<void> _announceDraft(
    Session session,
    int roomId,
    PollInfo draft,
  ) => RoomEvents.announce(
    session,
    roomId,
    () async => RoomEvents.toHostOnly(
      RoomEvent(
        type: RoomEventType.pollCreated,
        roomId: roomId,
        poll: draft,
        pollId: draft.pollId,
      ),
    ),
  );

  /// Host starts a draft poll: draft -> active. The room becomes `live`.
  /// A poll that is still running is closed first (one poll at a time).
  static Future<PollInfo> start(
    Session session,
    String roomCode,
    String hostToken,
    int pollId, {
    int? durationSeconds,
  }) async {
    final room = await Access.host(session, roomCode, hostToken);
    final durationMs = PollTiming.durationMs(durationSeconds);

    final outcome = await session.db.transaction((tx) async {
      // FOR UPDATE on the room row: two starts for the same room run one
      // after the other, so there is never more than one active poll.
      final current = await _lockRoom(
        session,
        room.id!,
        tx,
        LockMode.forUpdate,
      );
      _ensureNotEnded(current);
      final poll = await _pollInRoom(session, pollId, current.id!, tx);
      return _startInTx(session, tx, current, poll, durationMs);
    });

    await _afterStart(session, room.id!, outcome);
    return outcome.started;
  }

  /// Host creates and starts a poll in one step (one transaction: if any
  /// part fails, nothing is saved). A running poll is closed first.
  static Future<PollInfo> launch(
    Session session,
    String roomCode,
    String hostToken,
    String question,
    List<String> options, {
    int? durationSeconds,
    PollKind? kind,
    int? correctOption,
    int? ratingMin,
    int? ratingMax,
  }) async {
    final room = await Access.host(session, roomCode, hostToken);
    final cleanQuestion = Validate.question(question);
    final shape = PollShape.from(
      kind: kind,
      options: options,
      correctOption: correctOption,
      ratingMin: ratingMin,
      ratingMax: ratingMax,
    );
    final durationMs = PollTiming.durationMs(durationSeconds);

    final outcome = await session.db.transaction((tx) async {
      final current = await _lockRoom(
        session,
        room.id!,
        tx,
        LockMode.forUpdate,
      );
      _ensureNotEnded(current);
      final (poll, _) = await _insertDraft(
        session,
        tx,
        current.id!,
        cleanQuestion,
        shape,
      );
      return _startInTx(session, tx, current, poll, durationMs);
    });

    await _afterStart(session, room.id!, outcome);
    return outcome.started;
  }

  /// Host moves on from [afterPollId] to the next saved draft (the first in
  /// the host's order): draft -> active. The poll that was running, if any, is closed
  /// first; earlier polls and their results are kept as they are.
  ///
  /// Idempotent: if another poll was already started after [afterPollId]
  /// (a double click, or a second host tab), that poll is returned and
  /// nothing changes, so one click never skips a draft.
  static Future<PollInfo> startNext(
    Session session,
    String roomCode,
    String hostToken,
    int afterPollId, {
    int? durationSeconds,
  }) async {
    final room = await Access.host(session, roomCode, hostToken);
    final durationMs = PollTiming.durationMs(durationSeconds);

    final outcome = await session.db.transaction((tx) async {
      final current = await _lockRoom(
        session,
        room.id!,
        tx,
        LockMode.forUpdate,
      );
      _ensureNotEnded(current);
      final after = await _pollInRoom(session, afterPollId, current.id!, tx);
      if (after.status == PollStatus.draft) {
        throw _transition('Start this poll before moving past it', after);
      }
      final latest = await Poll.db.findFirstRow(
        session,
        where: (t) =>
            t.roomId.equals(current.id!) & t.startedAt.notEquals(null),
        orderByList: (t) => [
          t.startedAt.desc(),
          t.id.desc(),
        ],
        transaction: tx,
      );
      if (latest != null && latest.id != after.id) {
        return _StartOutcome(
          await _info(session, latest, tx, _now()),
          null,
          changed: false,
        );
      }
      final next = await Poll.db.findFirstRow(
        session,
        where: (t) =>
            t.roomId.equals(current.id!) & t.status.equals(PollStatus.draft),
        orderByList: (t) => [t.queuePosition, t.id],
        transaction: tx,
      );
      if (next == null) {
        throw cpError(
          CampusPulseErrorCode.noNextPoll,
          'There is no next poll. Create a new one.',
        );
      }
      return _startInTx(session, tx, current, next, durationMs);
    });

    if (outcome.changed) await _afterStart(session, room.id!, outcome);
    return outcome.started;
  }

  /// Host stops voting without revealing: active -> closed. Calling it on a
  /// poll that is already closed (or whose timer just ran out) returns it.
  static Future<PollInfo> end(
    Session session,
    String roomCode,
    String hostToken,
    int pollId,
  ) async {
    final room = await Access.host(session, roomCode, hostToken);

    final (PollInfo info, bool changed) = await session.db.transaction((
      tx,
    ) async {
      final current = await _lockRoom(
        session,
        room.id!,
        tx,
        LockMode.forUpdate,
      );
      _ensureNotEnded(current);
      final poll = await _pollInRoom(session, pollId, current.id!, tx);
      final now = _now();

      if (poll.status == PollStatus.closed) {
        return (await _info(session, poll, tx, now), false);
      }
      if (PollTiming.isExpired(poll, now)) {
        final closed = await Poll.db.updateRow(
          session,
          PollTiming.closeExpired(poll),
          transaction: tx,
        );
        return (await _info(session, closed, tx, now), true);
      }
      if (poll.status != PollStatus.active) {
        throw _transition('Only an active poll can be closed', poll);
      }
      final closed = await Poll.db.updateRow(
        session,
        poll.copyWith(status: PollStatus.closed, closedAt: now),
        transaction: tx,
      );
      return (await _info(session, closed, tx, now), true);
    });

    if (changed) await _announceClosed(session, room.id!, info);
    await _cancelExpiry(session, pollId);
    return info;
  }

  /// Host pauses the timer of an active poll. Voting pauses with it.
  static Future<PollInfo> pauseTimer(
    Session session,
    String roomCode,
    String hostToken,
    int pollId,
  ) async {
    final info = await _changeTimer(session, roomCode, hostToken, pollId, (
      poll,
      now,
    ) {
      if (!PollTiming.hasTimer(poll)) {
        throw _transition('This poll has no timer to pause', poll);
      }
      if (PollTiming.isPaused(poll)) {
        throw _transition('The timer is already paused', poll);
      }
      return PollTiming.pause(poll, now);
    });
    await _cancelExpiry(session, pollId);
    return info;
  }

  /// Host resumes a paused timer from where it stopped.
  static Future<PollInfo> resumeTimer(
    Session session,
    String roomCode,
    String hostToken,
    int pollId,
  ) async {
    final info = await _changeTimer(session, roomCode, hostToken, pollId, (
      poll,
      now,
    ) {
      if (!PollTiming.isPaused(poll)) {
        throw _transition('The timer is not paused', poll);
      }
      return PollTiming.resume(poll, now);
    });
    await _scheduleExpiry(session, info);
    return info;
  }

  /// Host adds a timer to an active poll that was started without one.
  static Future<PollInfo> startTimer(
    Session session,
    String roomCode,
    String hostToken,
    int pollId,
    int durationSeconds,
  ) async {
    final durationMs = PollTiming.durationMs(durationSeconds)!;
    final info = await _changeTimer(session, roomCode, hostToken, pollId, (
      poll,
      now,
    ) {
      if (PollTiming.hasTimer(poll)) {
        throw _transition('This poll already has a timer', poll);
      }
      return PollTiming.start(poll, durationMs, now);
    });
    await _scheduleExpiry(session, info);
    return info;
  }

  /// Host reveals results: active or closed -> revealed. Voting is over.
  ///
  /// The room row is locked FOR UPDATE. Votes hold FOR SHARE on the same row,
  /// so the reveal waits for votes in progress to commit, and any vote that
  /// starts later sees the poll as revealed and is rejected. The results
  /// returned here are therefore final: no vote can be added afterwards.
  static Future<PollResults> reveal(
    Session session,
    String roomCode,
    String hostToken,
    int pollId,
  ) async {
    final room = await Access.host(session, roomCode, hostToken);

    final (PollInfo revealed, PollResults results) = await session.db
        .transaction((tx) async {
          final current = await _lockRoom(
            session,
            room.id!,
            tx,
            LockMode.forUpdate,
          );
          _ensureNotEnded(current);

          final poll = await _pollInRoom(session, pollId, current.id!, tx);
          if (poll.status != PollStatus.active &&
              poll.status != PollStatus.closed) {
            throw _transition(
              'Only an active or closed poll can be revealed',
              poll,
            );
          }
          final now = _now();
          final updated = await Poll.db.updateRow(
            session,
            poll.copyWith(
              status: PollStatus.revealed,
              revealedAt: now,
              // A poll revealed straight from active closes at the same time.
              closedAt: poll.closedAt ?? _closedAtOnReveal(poll, now),
            ),
            transaction: tx,
          );
          // Quiz points are written here, once: a poll is revealed only
          // once (the status moves one way), and only the server knows the
          // right answer. Clients never send a score.
          if (updated.kind == PollKind.quiz) {
            await _scoreQuiz(session, updated.id!, tx);
          }
          final info = await _info(session, updated, tx, now);
          return (
            info,
            await ResultsService.forPoll(session, info, transaction: tx),
          );
        });

    await RoomEvents.announce(
      session,
      room.id!,
      () async => RoomEvents.toEveryone(
        RoomEvent(
          type: RoomEventType.resultsRevealed,
          roomId: room.id!,
          poll: revealed,
          pollId: revealed.pollId,
          totalVotes: results.totalVotes,
          results: results,
        ),
      ),
    );
    await _cancelExpiry(session, pollId);
    return results;
  }

  /// 1 point for each answer that picked the right option, 0 otherwise.
  static Future<void> _scoreQuiz(
    Session session,
    int pollId,
    Transaction tx,
  ) async {
    await session.db.unsafeExecute(
      'UPDATE "vote" AS v SET "points" = '
      'CASE WHEN o."isCorrect" THEN 1 ELSE 0 END '
      'FROM "poll_option" AS o '
      'WHERE v."pollId" = @pollId AND o."id" = v."optionId"',
      parameters: QueryParameters.named({'pollId': pollId}),
      transaction: tx,
    );
  }

  /// Run by [PollExpiryCall] when a timer should have ended. Closes the poll
  /// if, by the row's own data, its time is up; otherwise does nothing.
  static Future<void> closeIfExpired(Session session, int pollId) async {
    final poll = await Poll.db.findById(session, pollId);
    if (poll == null) return;

    final closed = await session.db.transaction((tx) async {
      await _lockRoom(session, poll.roomId, tx, LockMode.forUpdate);
      // Re-read under the lock: the host may have paused or ended it.
      final fresh = await Poll.db.findById(session, pollId, transaction: tx);
      if (fresh == null || !PollTiming.isExpired(fresh, _now())) return null;
      final row = await Poll.db.updateRow(
        session,
        PollTiming.closeExpired(fresh),
        transaction: tx,
      );
      return _info(session, row, tx, _now());
    });

    if (closed != null) await _announceClosed(session, poll.roomId, closed);
  }

  // ----------------------------------------------------------- internals --

  static DateTime _now() => DateTime.now().toUtc();

  /// A poll revealed while active stops at the reveal, or at its timer's
  /// end if that came first.
  static DateTime _closedAtOnReveal(Poll poll, DateTime now) =>
      PollTiming.isExpired(poll, now) ? poll.timerEndsAt! : now;

  static Future<(Poll, List<PollOption>)> _insertDraft(
    Session session,
    Transaction tx,
    int roomId,
    String question,
    PollShape shape, {
    int? durationMs,
  }) async {
    // New drafts go last in the queue.
    final last = await Poll.db.findFirstRow(
      session,
      where: (t) => t.roomId.equals(roomId) & t.status.equals(PollStatus.draft),
      orderBy: (t) => t.queuePosition.desc(),
      transaction: tx,
    );
    final poll = await Poll.db.insertRow(
      session,
      Poll(
        roomId: roomId,
        question: question,
        kind: shape.kind,
        status: PollStatus.draft,
        createdAt: _now(),
        queuePosition: (last?.queuePosition ?? 0) + 1,
        timerDurationMs: durationMs,
      ),
      transaction: tx,
    );
    final rows = await _insertOptions(session, tx, poll.id!, shape);
    return (poll, rows);
  }

  static Future<List<PollOption>> _insertOptions(
    Session session,
    Transaction tx,
    int pollId,
    PollShape shape,
  ) async {
    final options = shape.options;
    return options.isEmpty
        ? <PollOption>[]
        : await PollOption.db.insert(
            session,
            [
              for (var i = 0; i < options.length; i++)
                PollOption(
                  pollId: pollId,
                  optionText: options[i],
                  displayOrder: i,
                  isCorrect: i == shape.correctIndex,
                ),
            ],
            transaction: tx,
          );
  }

  /// Inside the room's FOR UPDATE lock: closes the running poll (if any),
  /// then starts [poll].
  static Future<_StartOutcome> _startInTx(
    Session session,
    Transaction tx,
    Room room,
    Poll poll,
    int? durationMs,
  ) async {
    if (poll.status != PollStatus.draft) {
      throw _transition('Only a draft poll can be started', poll);
    }
    final now = _now();

    PollInfo? closedPrevious;
    final running = await Poll.db.findFirstRow(
      session,
      where: (t) =>
          t.roomId.equals(room.id!) & t.status.equals(PollStatus.active),
      transaction: tx,
    );
    if (running != null) {
      final closed = await Poll.db.updateRow(
        session,
        PollTiming.isExpired(running, now)
            ? PollTiming.closeExpired(running)
            : running.copyWith(status: PollStatus.closed, closedAt: now),
        transaction: tx,
      );
      closedPrevious = await _info(session, closed, tx, now);
    }

    final eligible = await Participant.db.count(
      session,
      where: (t) => t.roomId.equals(room.id!) & t.removedAt.equals(null),
      transaction: tx,
    );
    var started = poll.copyWith(
      status: PollStatus.active,
      startedAt: now,
      eligibleCount: eligible,
    );
    // A timer given now wins over the one saved with the draft.
    final timerMs = durationMs ?? poll.timerDurationMs;
    if (timerMs != null) {
      started = PollTiming.start(started, timerMs, now);
    }
    started = await Poll.db.updateRow(session, started, transaction: tx);

    if (room.status == RoomStatus.waiting) {
      await Room.db.updateRow(
        session,
        room.copyWith(status: RoomStatus.live),
        transaction: tx,
      );
    }
    return _StartOutcome(
      await _info(session, started, tx, now),
      closedPrevious,
    );
  }

  /// After commit: tell the room, and schedule the timer's end.
  static Future<void> _afterStart(
    Session session,
    int roomId,
    _StartOutcome outcome,
  ) async {
    final previous = outcome.closedPrevious;
    if (previous != null) {
      await _announceClosed(session, roomId, previous);
      await _cancelExpiry(session, previous.pollId);
    }
    final started = outcome.started;
    await RoomEvents.announce(
      session,
      roomId,
      () async => RoomEvents.toEveryone(
        RoomEvent(
          type: RoomEventType.pollStarted,
          roomId: roomId,
          poll: started,
          pollId: started.pollId,
          totalVotes: 0,
        ),
      ),
    );
    await _scheduleExpiry(session, started);
  }

  /// Shared shape of pause / resume / add timer: lock, check the poll is
  /// running, apply [change], save, announce `pollTimerChanged`.
  static Future<PollInfo> _changeTimer(
    Session session,
    String roomCode,
    String hostToken,
    int pollId,
    Poll Function(Poll poll, DateTime now) change,
  ) async {
    final room = await Access.host(session, roomCode, hostToken);

    final info = await session.db.transaction((tx) async {
      final current = await _lockRoom(
        session,
        room.id!,
        tx,
        LockMode.forUpdate,
      );
      _ensureNotEnded(current);
      final poll = await _pollInRoom(session, pollId, current.id!, tx);
      final now = _now();
      if (poll.status != PollStatus.active || PollTiming.isExpired(poll, now)) {
        throw cpError(
          CampusPulseErrorCode.invalidPollTransition,
          'The timer can only be changed while the poll is running.',
        );
      }
      final updated = await Poll.db.updateRow(
        session,
        change(poll, now),
        transaction: tx,
      );
      return _info(session, updated, tx, now);
    });

    await RoomEvents.announce(
      session,
      room.id!,
      () async => RoomEvents.toEveryone(
        RoomEvent(
          type: RoomEventType.pollTimerChanged,
          roomId: room.id!,
          poll: info,
          pollId: info.pollId,
        ),
      ),
    );
    return info;
  }

  static Future<void> _announceClosed(
    Session session,
    int roomId,
    PollInfo poll,
  ) => RoomEvents.announce(
    session,
    roomId,
    () async => RoomEvents.toEveryone(
      RoomEvent(
        type: RoomEventType.pollClosed,
        roomId: roomId,
        poll: poll,
        pollId: poll.pollId,
      ),
    ),
  );

  static String _expiryId(int pollId) => 'poll-expiry-$pollId';

  /// Schedules the close for a running timer. Never fails the request: if
  /// scheduling fails, votes are still refused after the end time (each vote
  /// checks it) and clients still show the poll as closed (see PollViews).
  /// Where the host runs no future calls (Serverpod Cloud's Starter plan),
  /// an in-process timer sends the close instead ([LocalPollExpiry]).
  static Future<void> _scheduleExpiry(Session session, PollInfo poll) async {
    final endsAt = poll.timer?.endsAt;
    if (endsAt == null) return;
    LocalPollExpiry.cancel(poll.pollId);
    try {
      if (LocalPollExpiry.simulateNoFutureCalls) {
        throw StateError('FutureCalls is not initialized.');
      }
      await session.serverpod.futureCalls
          .callAtTime(endsAt, identifier: _expiryId(poll.pollId))
          .pollExpiryCall
          .closeIfExpired(poll.pollId);
    } catch (e) {
      session.log(
        'Future calls unavailable (${e.runtimeType}); the timer end of poll '
        '${poll.pollId} uses an in-process timer.',
        level: LogLevel.info,
      );
      LocalPollExpiry.arm(
        session.serverpod,
        poll.pollId,
        endsAt,
        closeIfExpired,
      );
    }
  }

  /// Removes a scheduled close that is no longer needed. Never fails the
  /// request: a stale call would find nothing to do anyway.
  static Future<void> _cancelExpiry(Session session, int pollId) async {
    LocalPollExpiry.cancel(pollId);
    try {
      await session.serverpod.futureCalls.cancel(_expiryId(pollId));
    } catch (e, stackTrace) {
      session.log(
        'Could not cancel the scheduled timer end of poll $pollId.',
        level: LogLevel.warning,
        exception: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Results of one poll, counted from the `vote` table. Read-only.
  ///
  /// The host may read any poll of the room (live counts included); a
  /// participant only a revealed one (`forbidden` otherwise), the same rule
  /// as the stream. Works in an ended room: members can still read it.
  static Future<PollResults> results(
    Session session,
    String roomCode,
    String token,
    int pollId,
  ) async {
    final access = await Access.member(session, roomCode, token);
    return session.db.transaction((tx) async {
      final poll = await _pollInRoom(session, pollId, access.room.id!, tx);
      if (access.role != ViewerRole.host &&
          poll.status != PollStatus.revealed) {
        throw cpError(
          CampusPulseErrorCode.forbidden,
          'Results are shown once the host reveals them.',
        );
      }
      final info = await _info(session, poll, tx, _now());
      return ResultsService.forPoll(session, info, transaction: tx);
    });
  }

  static Future<PollInfo> _info(
    Session session,
    Poll poll,
    Transaction tx,
    DateTime now,
  ) async {
    final options = await PollOption.db.find(
      session,
      where: (t) => t.pollId.equals(poll.id!),
      transaction: tx,
    );
    return PollViews.toInfo(poll, options, now: now);
  }

  static CampusPulseException _transition(String what, Poll poll) => cpError(
    CampusPulseErrorCode.invalidPollTransition,
    '$what; this poll is ${poll.status.name}.',
  );

  /// Re-reads the room inside the transaction with a row lock. Status checks
  /// must use this fresh row, not the one read before the transaction.
  static Future<Room> _lockRoom(
    Session session,
    int roomId,
    Transaction tx,
    LockMode lockMode,
  ) async {
    final room = await Room.db.findById(
      session,
      roomId,
      transaction: tx,
      lockMode: lockMode,
    );
    if (room == null) {
      throw cpError(CampusPulseErrorCode.roomNotFound, 'Room not found.');
    }
    return room;
  }

  static void _ensureNotEnded(Room room) {
    if (room.status == RoomStatus.ended) {
      throw cpError(CampusPulseErrorCode.roomEnded, 'This room has ended.');
    }
  }

  /// A poll id from the client is only a reference: it must belong to the
  /// room the caller is authorized for, otherwise it "does not exist".
  static Future<Poll> _pollInRoom(
    Session session,
    int pollId,
    int roomId,
    Transaction tx,
  ) async {
    final poll = await Poll.db.findFirstRow(
      session,
      where: (t) => t.id.equals(pollId) & t.roomId.equals(roomId),
      transaction: tx,
    );
    if (poll == null) {
      throw cpError(
        CampusPulseErrorCode.pollNotFound,
        'No poll with that id in this room.',
      );
    }
    return poll;
  }
}

class _StartOutcome {
  _StartOutcome(this.started, this.closedPrevious, {this.changed = true});
  final PollInfo started;
  final PollInfo? closedPrevious;

  /// False when nothing was started (an idempotent repeat).
  final bool changed;
}
