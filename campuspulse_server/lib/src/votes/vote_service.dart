import 'package:serverpod/serverpod.dart';

import '../common/errors.dart';
import '../common/room_access.dart';
import '../common/validation.dart';
import '../generated/protocol.dart';
import '../polls/poll_timing.dart';
import '../polls/poll_views.dart';
import '../realtime/room_events.dart';
import '../results/results_service.dart';

/// Vote business logic.
///
/// Every kind of answer is one [Vote] row per participant and poll, so the
/// one-answer-per-poll rule is the same unique index for every poll kind.
abstract final class VoteService {
  static const _uniqueVoteIndex = 'vote_poll_participant_unique_idx';

  /// One option: choice, rating and quiz polls. Identity comes only from
  /// [participantToken]; [pollId] and [optionId] are references that are
  /// checked against the caller's room.
  static Future<VoteReceipt> submit(
    Session session,
    String roomCode,
    String participantToken,
    int pollId,
    int optionId,
  ) => _answer(
    session,
    roomCode,
    participantToken,
    pollId,
    const {PollKind.choice, PollKind.rating, PollKind.quiz},
    (tx, poll, participant) async {
      final option = await _optionsOf(session, tx, poll, [optionId]);
      final vote = await _insertVote(
        session,
        tx,
        Vote(
          pollId: poll.id!,
          participantId: participant.id!,
          optionId: option.single.id!,
          createdAt: _now(),
        ),
      );
      return vote;
    },
  );

  /// One or more options: multiChoice polls.
  static Future<VoteReceipt> submitChoices(
    Session session,
    String roomCode,
    String participantToken,
    int pollId,
    List<int> optionIds,
  ) => _answer(
    session,
    roomCode,
    participantToken,
    pollId,
    const {PollKind.multiChoice},
    (tx, poll, participant) async {
      if (optionIds.isEmpty) {
        throw cpError(
          CampusPulseErrorCode.invalidInput,
          'Pick at least one option.',
        );
      }
      if (optionIds.toSet().length != optionIds.length) {
        throw cpError(
          CampusPulseErrorCode.invalidInput,
          'Each option can be picked once.',
        );
      }
      final options = await _optionsOf(session, tx, poll, optionIds);
      final vote = await _insertVote(
        session,
        tx,
        Vote(
          pollId: poll.id!,
          participantId: participant.id!,
          createdAt: _now(),
        ),
      );
      await VoteChoice.db.insert(
        session,
        [
          for (final o in options)
            VoteChoice(voteId: vote.id!, pollId: poll.id!, optionId: o.id!),
        ],
        transaction: tx,
      );
      return vote;
    },
  );

  /// A short text answer: wordCloud polls.
  static Future<VoteReceipt> submitText(
    Session session,
    String roomCode,
    String participantToken,
    int pollId,
    String text,
  ) {
    // Checked before any database work: bad input costs nothing.
    final word = Validate.word(text);
    return _answer(
      session,
      roomCode,
      participantToken,
      pollId,
      const {PollKind.wordCloud},
      (tx, poll, participant) => _insertVote(
        session,
        tx,
        Vote(
          pollId: poll.id!,
          participantId: participant.id!,
          text: word,
          createdAt: _now(),
        ),
      ),
    );
  }

  /// The checks every answer goes through, the [save] step for its kind,
  /// and the announcement after commit.
  static Future<VoteReceipt> _answer(
    Session session,
    String roomCode,
    String participantToken,
    int pollId,
    Set<PollKind> kinds,
    Future<Vote> Function(Transaction tx, Poll poll, Participant participant)
    save,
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
            PollTiming.isExpired(poll, _now())) {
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

        // 5. The answer must fit the kind of poll.
        if (!kinds.contains(poll.kind)) {
          throw cpError(
            CampusPulseErrorCode.invalidInput,
            'This poll takes a different kind of answer.',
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

        // 7. Save. If two requests from the same participant race past
        //    step 6, the unique index lets exactly one insert succeed; the
        //    other raises a unique violation, handled below.
        final vote = await save(tx, poll, participant);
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
    // results. Counts are read from PostgreSQL after commit, so they include
    // this vote. When many votes land at once, two events can arrive out of
    // order (a count of 4 after 5). Votes are never removed, so clients keep
    // the highest totalVotes seen for a poll; the reveal, the snapshot and
    // getRoomState always give exact numbers.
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

  /// The options [ids] of [poll], all of which must belong to it.
  static Future<List<PollOption>> _optionsOf(
    Session session,
    Transaction tx,
    Poll poll,
    List<int> ids,
  ) async {
    final options = await PollOption.db.find(
      session,
      where: (t) => t.id.inSet(ids.toSet()) & t.pollId.equals(poll.id!),
      transaction: tx,
    );
    if (options.length != ids.toSet().length) {
      throw cpError(
        CampusPulseErrorCode.invalidOption,
        'That option does not belong to this poll.',
      );
    }
    return options;
  }

  static Future<Vote> _insertVote(Session session, Transaction tx, Vote v) =>
      Vote.db.insertRow(session, v, transaction: tx);

  static DateTime _now() => DateTime.now().toUtc();

  static CampusPulseException _alreadyVoted() => cpError(
    CampusPulseErrorCode.alreadyVoted,
    'You have already voted in this poll.',
  );

  /// Total answers in [pollId], and [participantId]'s own answer: its
  /// vote row (null if none) and, for multiChoice, the options picked.
  static Future<(int total, Vote? mine, List<int>? picked)> progress(
    Session session,
    int pollId,
    int? participantId,
  ) async {
    final total = await Vote.db.count(
      session,
      where: (t) => t.pollId.equals(pollId),
    );
    if (participantId == null) return (total, null, null);
    final mine = await Vote.db.findFirstRow(
      session,
      where: (t) =>
          t.pollId.equals(pollId) & t.participantId.equals(participantId),
    );
    if (mine == null || mine.optionId != null || mine.text != null) {
      return (total, mine, null);
    }
    final picked = await VoteChoice.db.find(
      session,
      where: (t) => t.voteId.equals(mine.id!),
      orderBy: (t) => t.optionId,
    );
    return (total, mine, [for (final c in picked) c.optionId]);
  }
}
