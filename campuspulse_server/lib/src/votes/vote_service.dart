import 'package:serverpod/serverpod.dart';

import '../common/errors.dart';
import '../common/room_access.dart';
import '../generated/protocol.dart';
import '../polls/poll_timing.dart';
import '../polls/poll_views.dart';
import '../realtime/room_events.dart';
import '../results/results_service.dart';

/// Vote business logic.
abstract final class VoteService {
  static const _uniqueVoteIndex = 'vote_poll_participant_unique_idx';

  /// Saves one vote. Identity comes only from [participantToken]; [pollId]
  /// and [optionId] are references that are checked against the caller's room.
  static Future<VoteReceipt> submit(
    Session session,
    String roomCode,
    String participantToken,
    int pollId,
    int optionId,
  ) async {
    // 1. Authenticate: a participant of THIS room (host cannot vote).
    final access = await Access.participant(
      session,
      roomCode,
      participantToken,
    );
    final participant = access.participant!;

    final VoteReceipt receipt;
    try {
      receipt = await session.db.transaction((tx) async {
        // 2. FOR SHARE on the room row: many votes can run at once, but a
        //    reveal or end-room (which lock FOR UPDATE) waits for them, so a
        //    vote is either fully counted before the reveal or rejected after.
        final room = await Room.db.findById(
          session,
          access.room.id!,
          transaction: tx,
          lockMode: LockMode.forShare,
        );
        if (room == null) {
          throw cpError(CampusPulseErrorCode.roomNotFound, 'Room not found.');
        }
        if (room.status == RoomStatus.ended) {
          throw cpError(CampusPulseErrorCode.roomEnded, 'This room has ended.');
        }
        await Access.stillMember(session, participant, tx);

        // 3. The poll must belong to this room.
        final poll = await Poll.db.findFirstRow(
          session,
          where: (t) => t.id.equals(pollId) & t.roomId.equals(room.id!),
          transaction: tx,
        );
        if (poll == null) {
          throw cpError(
            CampusPulseErrorCode.pollNotFound,
            'No poll with that id in this room.',
          );
        }

        // 4. The poll must be accepting votes. The end time is checked here,
        //    against the server clock, so a vote after the timer ran out is
        //    refused even if the scheduled close has not run yet.
        if (poll.status == PollStatus.draft) {
          throw cpError(
            CampusPulseErrorCode.pollNotActive,
            'This poll has not started yet.',
          );
        }
        if (poll.status != PollStatus.active ||
            PollTiming.isExpired(poll, DateTime.now().toUtc())) {
          throw cpError(
            CampusPulseErrorCode.votingClosed,
            'Voting for this poll is closed.',
          );
        }
        if (PollTiming.isPaused(poll)) {
          throw cpError(
            CampusPulseErrorCode.votingPaused,
            'Voting is paused. Try again when the host resumes it.',
          );
        }

        // 5. The option must belong to this exact poll.
        final option = await PollOption.db.findFirstRow(
          session,
          where: (t) => t.id.equals(optionId) & t.pollId.equals(poll.id!),
          transaction: tx,
        );
        if (option == null) {
          throw cpError(
            CampusPulseErrorCode.invalidOption,
            'That option does not belong to this poll.',
          );
        }

        // 6. Friendly early answer for the normal "voted twice" case.
        final existing = await Vote.db.findFirstRow(
          session,
          where: (t) =>
              t.pollId.equals(poll.id!) &
              t.participantId.equals(participant.id!),
          transaction: tx,
        );
        if (existing != null) throw _alreadyVoted();

        // 7. Insert. If two requests from the same participant race past
        //    step 6, the unique index lets exactly one insert succeed; the
        //    other raises a unique violation, handled below.
        final vote = await Vote.db.insertRow(
          session,
          Vote(
            pollId: poll.id!,
            participantId: participant.id!,
            optionId: option.id!,
            createdAt: DateTime.now().toUtc(),
          ),
          transaction: tx,
        );
        final total = await Vote.db.count(
          session,
          where: (t) => t.pollId.equals(poll.id!),
          transaction: tx,
        );
        return VoteReceipt(
          pollId: vote.pollId,
          optionId: vote.optionId,
          totalVotes: total,
          votedAt: vote.createdAt,
        );
      });
    } on DatabaseUniqueViolationException catch (e) {
      // The transaction was rolled back; nothing was saved for this request.
      if (e.constraintName == _uniqueVoteIndex) throw _alreadyVoted();
      rethrow;
    }

    // Only reached after a successful commit: a rejected vote announces
    // nothing. Participants get the total only; the host also gets live
    // per-option results. Counts are read from PostgreSQL after commit, so
    // they include this vote. When many votes land at once, two events can
    // arrive out of order (a count of 4 after 5). Votes are never removed,
    // so clients keep the highest totalVotes seen for a poll; the reveal,
    // the snapshot and getRoomState always give exact numbers.
    final roomId = access.room.id!;
    await RoomEvents.announce(session, roomId, () async {
      final poll = await PollViews.byId(session, pollId);
      final results = await ResultsService.forPoll(session, poll!);
      return RoomBroadcast(
        publicEvent: RoomEvent(
          type: RoomEventType.voteCountChanged,
          roomId: roomId,
          pollId: pollId,
          totalVotes: results.totalVotes,
        ),
        hostEvent: RoomEvent(
          type: RoomEventType.voteCountChanged,
          roomId: roomId,
          pollId: pollId,
          totalVotes: results.totalVotes,
          results: results,
        ),
      );
    });
    return receipt;
  }

  static CampusPulseException _alreadyVoted() => cpError(
    CampusPulseErrorCode.alreadyVoted,
    'You have already voted in this poll.',
  );

  /// Total votes in [pollId], and the option [participantId] chose (if any).
  static Future<(int total, int? optionId)> progress(
    Session session,
    int pollId,
    int? participantId,
  ) async {
    final total = await Vote.db.count(
      session,
      where: (t) => t.pollId.equals(pollId),
    );
    if (participantId == null) return (total, null);
    final mine = await Vote.db.findFirstRow(
      session,
      where: (t) =>
          t.pollId.equals(pollId) & t.participantId.equals(participantId),
    );
    return (total, mine?.optionId);
  }
}
