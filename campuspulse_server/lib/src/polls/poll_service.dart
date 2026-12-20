import 'package:serverpod/serverpod.dart';

import '../common/errors.dart';
import '../common/room_access.dart';
import '../common/validation.dart';
import '../generated/protocol.dart';
import '../realtime/room_events.dart';
import '../results/results_service.dart';
import 'poll_views.dart';

/// Poll business logic. Endpoints stay thin and call into here.
abstract final class PollService {
  /// Host creates a poll in `draft` state with its options.
  static Future<PollInfo> create(
    Session session,
    String roomCode,
    String hostToken,
    String question,
    List<String> options,
  ) async {
    final room = await Access.host(session, roomCode, hostToken);
    final cleanQuestion = Validate.question(question);
    final cleanOptions = Validate.options(options);

    // Poll and options are saved together or not at all.
    final created = await session.db.transaction((tx) async {
      // FOR SHARE: blocks a concurrent endRoom until we commit, so a poll is
      // never added to a room that is ending at the same moment.
      final current = await _lockRoom(session, room.id!, tx, LockMode.forShare);
      _ensureNotEnded(current);

      final poll = await Poll.db.insertRow(
        session,
        Poll(
          roomId: current.id!,
          question: cleanQuestion,
          status: PollStatus.draft,
          createdAt: DateTime.now().toUtc(),
        ),
        transaction: tx,
      );
      final rows = await PollOption.db.insert(
        session,
        [
          for (var i = 0; i < cleanOptions.length; i++)
            PollOption(
              pollId: poll.id!,
              optionText: cleanOptions[i],
              displayOrder: i,
            ),
        ],
        transaction: tx,
      );
      return PollViews.toInfo(poll, rows);
    });

    // Drafts are private to the host.
    await RoomEvents.announce(
      session,
      room.id!,
      () async => RoomEvents.toHostOnly(
        RoomEvent(
          type: RoomEventType.pollCreated,
          roomId: room.id!,
          poll: created,
          pollId: created.pollId,
        ),
      ),
    );
    return created;
  }

  /// Host starts a draft poll: draft -> active. The room becomes `live`.
  static Future<PollInfo> start(
    Session session,
    String roomCode,
    String hostToken,
    int pollId,
  ) async {
    final room = await Access.host(session, roomCode, hostToken);

    final started = await session.db.transaction((tx) async {
      // FOR UPDATE on the room row: two startPoll calls for the same room run
      // one after the other, so the "no other active poll" check below
      // cannot be passed by both (a double-tap cannot create two active polls).
      final current = await _lockRoom(
        session,
        room.id!,
        tx,
        LockMode.forUpdate,
      );
      _ensureNotEnded(current);

      final poll = await _pollInRoom(session, pollId, current.id!, tx);
      if (poll.status != PollStatus.draft) {
        throw cpError(
          CampusPulseErrorCode.invalidPollTransition,
          'Only a draft poll can be started; this poll is ${poll.status.name}.',
        );
      }
      final alreadyActive = await Poll.db.findFirstRow(
        session,
        where: (t) =>
            t.roomId.equals(current.id!) & t.status.equals(PollStatus.active),
        transaction: tx,
      );
      if (alreadyActive != null) {
        throw cpError(
          CampusPulseErrorCode.invalidPollTransition,
          'Another poll is already active. Reveal its results first.',
        );
      }

      final started = await Poll.db.updateRow(
        session,
        poll.copyWith(
          status: PollStatus.active,
          startedAt: DateTime.now().toUtc(),
        ),
        transaction: tx,
      );
      if (current.status == RoomStatus.waiting) {
        await Room.db.updateRow(
          session,
          current.copyWith(status: RoomStatus.live),
          transaction: tx,
        );
      }
      final options = await PollOption.db.find(
        session,
        where: (t) => t.pollId.equals(started.id!),
        transaction: tx,
      );
      return PollViews.toInfo(started, options);
    });

    await RoomEvents.announce(
      session,
      room.id!,
      () async => RoomEvents.toEveryone(
        RoomEvent(
          type: RoomEventType.pollStarted,
          roomId: room.id!,
          poll: started,
          pollId: started.pollId,
          totalVotes: 0,
        ),
      ),
    );
    return started;
  }

  /// Host reveals results: active -> revealed. Voting closes at that moment.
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
          if (poll.status != PollStatus.active) {
            throw cpError(
              CampusPulseErrorCode.invalidPollTransition,
              'Only an active poll can be revealed; this poll is '
              '${poll.status.name}.',
            );
          }
          final updated = await Poll.db.updateRow(
            session,
            poll.copyWith(
              status: PollStatus.revealed,
              revealedAt: DateTime.now().toUtc(),
            ),
            transaction: tx,
          );
          final options = await PollOption.db.find(
            session,
            where: (t) => t.pollId.equals(updated.id!),
            transaction: tx,
          );
          final info = PollViews.toInfo(updated, options);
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
    return results;
  }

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
