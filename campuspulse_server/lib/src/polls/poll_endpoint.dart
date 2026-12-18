import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../votes/vote_service.dart';
import 'poll_service.dart';

/// Poll lifecycle. Called from Flutter as `client.poll.<method>(...)`.
class PollEndpoint extends Endpoint {
  /// Host creates a poll (status `draft`, invisible to participants).
  ///
  /// Input: question 1-200 characters; 2-6 options, each 1-80 characters,
  /// no duplicates (ignoring case). Options keep the given order.
  ///
  /// Errors: `invalidInput`, `roomNotFound`, `roomEnded`,
  /// `unauthorized` (bad token), `forbidden` (participant token).
  Future<PollInfo> createPoll(
    Session session,
    String roomCode,
    String hostToken,
    String question,
    List<String> options,
  ) => PollService.create(session, roomCode, hostToken, question, options);

  /// Host starts a draft poll: it becomes `active` and the room `live`.
  /// Only one poll per room can be active at a time.
  ///
  /// Errors: `roomNotFound`, `roomEnded`, `pollNotFound` (not in this room),
  /// `invalidPollTransition` (not a draft, or another poll is active),
  /// `unauthorized`, `forbidden`.
  Future<PollInfo> startPoll(
    Session session,
    String roomCode,
    String hostToken,
    int pollId,
  ) => PollService.start(session, roomCode, hostToken, pollId);

  /// Participant casts their single vote in an active poll.
  ///
  /// Returns a [VoteReceipt] with the total number of votes only (per-option
  /// counts stay hidden until the host reveals results).
  ///
  /// Errors: `unauthorized`, `forbidden` (host token), `roomNotFound`,
  /// `roomEnded`, `pollNotFound` (not in this room), `pollNotActive`,
  /// `invalidOption` (option of another poll), `alreadyVoted`.
  Future<VoteReceipt> submitVote(
    Session session,
    String roomCode,
    String participantToken,
    int pollId,
    int optionId,
  ) => VoteService.submit(
    session,
    roomCode,
    participantToken,
    pollId,
    optionId,
  );
}
