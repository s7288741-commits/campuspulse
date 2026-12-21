import 'dart:async';

import 'package:serverpod/serverpod.dart';

import '../common/errors.dart';
import '../common/room_access.dart';
import '../common/tokens.dart';
import '../common/validation.dart';
import '../generated/protocol.dart';
import '../polls/poll_views.dart';
import '../qa/qa_views.dart';
import '../realtime/room_events.dart';
import '../results/results_service.dart';
import '../votes/vote_service.dart';
import 'room_codes.dart';

/// Room business logic. Endpoints stay thin and call into here.
abstract final class RoomService {
  /// How many room codes to try before giving up. With ~1 billion codes a
  /// single collision is already rare; eight in a row means something is
  /// badly wrong, so we fail loudly instead of looping forever.
  static const maxCodeAttempts = 8;

  static Future<RoomCreated> create(
    Session session,
    String roomName, {
    String? description,
  }) async {
    final name = Validate.roomName(roomName);
    final about = Validate.roomDescription(description);
    final hostToken = Tokens.generate();
    final hostTokenHash = Tokens.hash(hostToken);

    for (var attempt = 1; attempt <= maxCodeAttempts; attempt++) {
      try {
        // The unique index on room_code is the real guarantee: if two hosts
        // draw the same code at the same moment, exactly one insert wins.
        final room = await Room.db.insertRow(
          session,
          Room(
            roomCode: RoomCodes.next(),
            roomName: name,
            description: about,
            hostTokenHash: hostTokenHash,
            status: RoomStatus.waiting,
            createdAt: DateTime.now().toUtc(),
          ),
        );
        return RoomCreated(
          hostToken: hostToken,
          state: await buildState(session, room, ViewerRole.host, null),
        );
      } on DatabaseUniqueViolationException catch (e) {
        if (e.constraintName != 'room_code_unique_idx') rethrow;
        session.log(
          'Room code collision (attempt $attempt of $maxCodeAttempts); retrying.',
          level: LogLevel.warning,
        );
      }
    }
    throw StateError(
      'Could not allocate a unique room code after $maxCodeAttempts attempts.',
    );
  }

  static Future<JoinResult> join(
    Session session,
    String roomCode,
    String nickname,
  ) async {
    final found = await Access.findRoom(session, roomCode);
    final name = Validate.nickname(nickname);

    final token = Tokens.generate();
    Participant participant;
    Room room;
    try {
      (room, participant) = await session.db.transaction((tx) async {
        // FOR SHARE: a lock change or the room ending (FOR UPDATE) waits
        // for this join, and this join sees the room's latest state.
        final current = await Room.db.findById(
          session,
          found.id!,
          transaction: tx,
          lockMode: LockMode.forShare,
        );
        if (current == null) {
          throw cpError(CampusPulseErrorCode.roomNotFound, 'Room not found.');
        }
        if (current.status == RoomStatus.ended) {
          throw cpError(
            CampusPulseErrorCode.roomEnded,
            'This room has ended.',
          );
        }
        if (current.locked) {
          throw cpError(
            CampusPulseErrorCode.roomLocked,
            'This room is locked. Ask the host to unlock it.',
          );
        }
        final inserted = await Participant.db.insertRow(
          session,
          Participant(
            roomId: current.id!,
            nickname: name,
            nicknameKey: name.toLowerCase(),
            tokenHash: Tokens.hash(token),
            joinedAt: DateTime.now().toUtc(),
          ),
          transaction: tx,
        );
        return (current, inserted);
      });
    } on DatabaseUniqueViolationException catch (e) {
      // The unique (roomId, nicknameKey) index ignores case and also covers
      // two people picking the same name at the same instant.
      if (e.constraintName == 'participant_room_nickname_key_unique_idx') {
        throw cpError(
          CampusPulseErrorCode.nicknameTaken,
          'The nickname "$name" is already taken in this room.',
        );
      }
      rethrow;
    }

    await RoomEvents.announce(session, room.id!, () async {
      final count = await activeCount(session, room.id!);
      return RoomEvents.toEveryone(
        RoomEvent(
          type: RoomEventType.participantJoined,
          roomId: room.id!,
          participant: ParticipantInfo(
            participantId: participant.id!,
            nickname: participant.nickname,
            joinedAt: participant.joinedAt,
          ),
          participantCount: count,
        ),
      );
    });

    return JoinResult(
      participantToken: token,
      participantId: participant.id!,
      state: await buildState(
        session,
        room,
        ViewerRole.participant,
        participant.id,
      ),
    );
  }

  static Future<RoomState> getState(
    Session session,
    String roomCode,
    String token,
  ) async {
    final access = await Access.member(session, roomCode, token);
    return buildState(
      session,
      access.room,
      access.role,
      access.participant?.id,
    );
  }

  /// Reads the current state from PostgreSQL (the source of truth).
  static Future<RoomState> buildState(
    Session session,
    Room room,
    ViewerRole viewerRole,
    int? viewerParticipantId,
  ) async {
    final participants = await Participant.db.find(
      session,
      where: (t) => t.roomId.equals(room.id!) & t.removedAt.equals(null),
      orderBy: (t) => t.id,
    );
    final polls = await PollViews.forRoom(session, room.id!);
    final currentPoll = PollViews.current(polls);
    final (int, Vote?, List<int>?)? progress = currentPoll == null
        ? null
        : await VoteService.progress(
            session,
            currentPoll.pollId,
            viewerParticipantId,
          );
    // Results visibility: the host always sees live counts; participants
    // only once the poll is revealed (before that, only the total).
    final PollResults? results =
        currentPoll != null &&
            (viewerRole == ViewerRole.host ||
                currentPoll.status == PollStatus.revealed)
        ? await ResultsService.forPoll(session, currentPoll)
        : null;
    return RoomState(
      room: toInfo(room),
      viewerRole: viewerRole,
      viewerParticipantId: viewerParticipantId,
      currentPoll: currentPoll,
      currentPollTotalVotes: progress?.$1,
      viewerVoteOptionId: progress?.$2?.optionId,
      viewerAnswered: progress?.$2 != null,
      viewerVoteOptionIds: progress?.$3,
      viewerVoteText: progress?.$2?.text,
      currentPollResults: results,
      questions: await QaViews.forViewer(
        session,
        room.id!,
        viewerRole,
        viewerParticipantId,
      ),
      // Drafts are host-only: participants must not see upcoming questions.
      polls: viewerRole == ViewerRole.host ? polls : null,
      participants: [
        for (final p in participants)
          ParticipantInfo(
            participantId: p.id!,
            nickname: p.nickname,
            joinedAt: p.joinedAt,
          ),
      ],
    );
  }

  /// Host ends the room. Idempotent: ending an ended room just returns it.
  ///
  /// An active poll is closed and revealed, so its final results stay
  /// visible to everyone who reads the ended room.
  static Future<RoomState> end(
    Session session,
    String roomCode,
    String hostToken,
  ) async {
    final room = await Access.host(session, roomCode, hostToken);

    final (Room ended, bool changed) = await session.db.transaction((tx) async {
      // FOR UPDATE waits for votes in progress (they hold FOR SHARE), so
      // every vote is either saved before the room ends or rejected after.
      final current = await Room.db.findById(
        session,
        room.id!,
        transaction: tx,
        lockMode: LockMode.forUpdate,
      );
      if (current == null) {
        throw cpError(CampusPulseErrorCode.roomNotFound, 'Room not found.');
      }
      if (current.status == RoomStatus.ended) return (current, false);

      final now = DateTime.now().toUtc();
      final active = await Poll.db.findFirstRow(
        session,
        where: (t) =>
            t.roomId.equals(current.id!) & t.status.equals(PollStatus.active),
        transaction: tx,
      );
      if (active != null) {
        await Poll.db.updateRow(
          session,
          active.copyWith(
            status: PollStatus.revealed,
            revealedAt: now,
            closedAt:
                active.timerEndsAt != null && !now.isBefore(active.timerEndsAt!)
                ? active.timerEndsAt
                : now,
          ),
          transaction: tx,
        );
      }
      final updated = await Room.db.updateRow(
        session,
        current.copyWith(status: RoomStatus.ended, endedAt: now),
        transaction: tx,
      );
      return (updated, true);
    });

    if (changed) {
      await RoomEvents.announce(
        session,
        ended.id!,
        () async => RoomEvents.toEveryone(
          RoomEvent(
            type: RoomEventType.roomEnded,
            roomId: ended.id!,
            room: toInfo(ended),
          ),
        ),
      );
    }
    return buildState(session, ended, ViewerRole.host, null);
  }

  /// Real-time updates for one room, for its host or a participant.
  ///
  /// 1. Authenticate first: a bad token or another room's token fails
  ///    before any data is sent.
  /// 2. Subscribe to the room's channel BEFORE reading the snapshot, so a
  ///    change made while the snapshot is being read is not lost: it is
  ///    buffered and delivered right after the snapshot.
  /// 3. Send a `snapshot` (full state from PostgreSQL), then live events,
  ///    each filtered for the subscriber's role.
  /// 4. Close after `roomEnded`.
  static Stream<RoomEvent> stream(
    Session session,
    String roomCode,
    String token,
  ) async* {
    final access = await Access.member(session, roomCode, token);
    final roomId = access.room.id!;

    final updates = session.messages.createStream<RoomBroadcast>(
      RoomEvents.channel(roomId),
    );

    final fresh = await Room.db.findById(session, roomId);
    final state = await buildState(
      session,
      fresh!,
      access.role,
      access.participant?.id,
    );
    yield RoomEvent(
      type: RoomEventType.snapshot,
      roomId: roomId,
      state: state,
    );
    if (state.room.status == RoomStatus.ended) return;

    // `yield*`, not `await for`: an async* generator only notices that the
    // client cancelled at a yield. Inside `await for` it would keep waiting
    // for the room's next event; `yield*` passes the cancel straight to the
    // channel subscription, so a disconnect frees it at once.
    yield* _liveEvents(updates, access.role, access.participant?.id);
  }

  /// Channel broadcasts -> the events this viewer may see. Ends after
  /// roomEnded.
  static Stream<RoomEvent> _liveEvents(
    Stream<RoomBroadcast> updates,
    ViewerRole role,
    int? participantId,
  ) => updates.transform(
    StreamTransformer.fromHandlers(
      handleData: (broadcast, sink) {
        final event = RoomEvents.forViewer(broadcast, role, participantId);
        if (event == null) return; // e.g. a host-only event
        sink.add(event);
        if (event.type == RoomEventType.roomEnded) sink.close();
        // A removed participant gets the event about themselves, then the
        // stream ends: their token no longer works for anything.
        if (event.type == RoomEventType.participantRemoved &&
            participantId != null &&
            event.participant?.participantId == participantId) {
          sink.close();
        }
      },
    ),
  );

  /// Public facts about a room, for the "you're joining ..." screen before
  /// someone has a token. The code is the invitation: this reveals nothing
  /// that joinRoom with the same code would not.
  static Future<RoomInfo> preview(Session session, String roomCode) async =>
      toInfo(await Access.findRoom(session, roomCode));

  static RoomInfo toInfo(Room room) => RoomInfo(
    roomId: room.id!,
    roomCode: room.roomCode,
    roomName: room.roomName,
    description: room.description,
    status: room.status,
    createdAt: room.createdAt,
    endedAt: room.endedAt,
    locked: room.locked,
  );

  /// Participants still in the room (removed ones do not count).
  static Future<int> activeCount(
    Session session,
    int roomId, {
    Transaction? transaction,
  }) => Participant.db.count(
    session,
    where: (t) => t.roomId.equals(roomId) & t.removedAt.equals(null),
    transaction: transaction,
  );

  /// Host locks or unlocks the room. Idempotent; only a real change is
  /// announced. A locked room refuses joins; members already in it stay.
  static Future<RoomInfo> setLock(
    Session session,
    String roomCode,
    String hostToken,
    bool locked,
  ) async {
    final room = await Access.host(session, roomCode, hostToken);
    final (Room saved, bool changed) = await session.db.transaction((tx) async {
      final current = await Room.db.findById(
        session,
        room.id!,
        transaction: tx,
        lockMode: LockMode.forUpdate,
      );
      if (current == null) {
        throw cpError(CampusPulseErrorCode.roomNotFound, 'Room not found.');
      }
      if (current.status == RoomStatus.ended) {
        throw cpError(CampusPulseErrorCode.roomEnded, 'This room has ended.');
      }
      if (current.locked == locked) return (current, false);
      final updated = await Room.db.updateRow(
        session,
        current.copyWith(locked: locked),
        transaction: tx,
      );
      return (updated, true);
    });
    final info = toInfo(saved);
    if (changed) {
      await RoomEvents.announce(
        session,
        saved.id!,
        () async => RoomEvents.toEveryone(
          RoomEvent(
            type: RoomEventType.roomUpdated,
            roomId: saved.id!,
            room: info,
          ),
        ),
      );
    }
    return info;
  }

  /// Host removes a participant. Their token stops working at once (every
  /// call and their stream), their nickname stays reserved, and votes they
  /// already cast stay in the results: they were valid when cast. If they
  /// had not voted in the running poll, it expects one vote fewer.
  /// Idempotent: removing a removed participant changes nothing.
  static Future<RoomState> removeParticipant(
    Session session,
    String roomCode,
    String hostToken,
    int participantId,
  ) async {
    final room = await Access.host(session, roomCode, hostToken);
    final (Participant removed, bool changed, int count) = await session.db
        .transaction((tx) async {
          // FOR UPDATE waits for votes in progress (they hold FOR SHARE):
          // each vote is saved before the removal or refused after it.
          await Room.db.findById(
            session,
            room.id!,
            transaction: tx,
            lockMode: LockMode.forUpdate,
          );
          final target = await Participant.db.findFirstRow(
            session,
            where: (t) =>
                t.id.equals(participantId) & t.roomId.equals(room.id!),
            transaction: tx,
          );
          if (target == null) {
            throw cpError(
              CampusPulseErrorCode.participantNotFound,
              'No such participant in this room.',
            );
          }
          if (target.removedAt != null) {
            return (
              target,
              false,
              await activeCount(session, room.id!, transaction: tx),
            );
          }
          final saved = await Participant.db.updateRow(
            session,
            target.copyWith(removedAt: DateTime.now().toUtc()),
            transaction: tx,
          );
          final active = await Poll.db.findFirstRow(
            session,
            where: (t) =>
                t.roomId.equals(room.id!) & t.status.equals(PollStatus.active),
            transaction: tx,
          );
          if (active != null && active.eligibleCount > 0) {
            final voted = await Vote.db.count(
              session,
              where: (t) =>
                  t.pollId.equals(active.id!) &
                  t.participantId.equals(participantId),
              transaction: tx,
            );
            if (voted == 0) {
              await Poll.db.updateRow(
                session,
                active.copyWith(eligibleCount: active.eligibleCount - 1),
                transaction: tx,
              );
            }
          }
          return (
            saved,
            true,
            await activeCount(session, room.id!, transaction: tx),
          );
        });
    if (changed) {
      await RoomEvents.announce(
        session,
        room.id!,
        () async => RoomEvents.toEveryone(
          RoomEvent(
            type: RoomEventType.participantRemoved,
            roomId: room.id!,
            participant: ParticipantInfo(
              participantId: removed.id!,
              nickname: removed.nickname,
              joinedAt: removed.joinedAt,
            ),
            participantCount: count,
          ),
        ),
      );
    }
    final fresh = await Room.db.findById(session, room.id!);
    return buildState(session, fresh!, ViewerRole.host, null);
  }
}
