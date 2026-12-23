import 'package:serverpod/serverpod.dart';

import '../common/rate_limit.dart';
import '../generated/protocol.dart';
import '../votes/vote_service.dart';
import 'poll_service.dart';

/// Poll lifecycle. Called from Flutter as `client.poll.<method>(...)`.
class PollEndpoint extends Endpoint {
  /// Host creates a poll (status `draft`, invisible to participants).
  ///
  /// Input: question 1-200 characters. [kind] (default `choice`) decides
  /// the rest:
  /// - `choice`, `multiChoice`: 2-6 options, each 1-80 characters, no
  ///   duplicates (ignoring case). Options keep the given order.
  /// - `quiz`: the same options, and [correctOption], the index of the right
  ///   one. It stays on the server until the poll is revealed.
  /// - `rating`: no options; a scale from [ratingMin] (default 1) to
  ///   [ratingMax] (default 5), within 0-10. The server writes the options.
  /// - `wordCloud`: no options; people answer with a short text.
  ///
  /// [durationSeconds] (10-3600) is kept with the draft and used when it
  /// starts.
  ///
  /// Errors: `invalidInput`, `roomNotFound`, `roomEnded`,
  /// `unauthorized` (bad token), `forbidden` (participant token).
  Future<PollInfo> createPoll(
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
  }) {
    RateLimit.byToken(session, Limits.host, hostToken);
    return PollService.create(
      session,
      roomCode,
      hostToken,
      question,
      options,
      kind: kind,
      correctOption: correctOption,
      ratingMin: ratingMin,
      ratingMax: ratingMax,
      durationSeconds: durationSeconds,
    );
  }

  /// Host rewrites a saved draft. Input rules as [createPoll]; the draft
  /// keeps its place in the queue, and leaving out [durationSeconds] makes
  /// it untimed.
  ///
  /// Errors: as [createPoll], plus `pollNotFound` (not in this room) and
  /// `invalidPollTransition` (already started).
  Future<PollInfo> updateDraftPoll(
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
  }) {
    RateLimit.byToken(session, Limits.host, hostToken);
    return PollService.updateDraft(
      session,
      roomCode,
      hostToken,
      pollId,
      question,
      options,
      kind: kind,
      correctOption: correctOption,
      ratingMin: ratingMin,
      ratingMax: ratingMax,
      durationSeconds: durationSeconds,
    );
  }

  /// Host deletes a saved draft. Started polls cannot be deleted.
  ///
  /// Errors: `roomNotFound`, `roomEnded`, `pollNotFound`,
  /// `invalidPollTransition` (already started), `unauthorized`, `forbidden`.
  Future<void> deleteDraftPoll(
    Session session,
    String roomCode,
    String hostToken,
    int pollId,
  ) {
    RateLimit.byToken(session, Limits.host, hostToken);
    return PollService.deleteDraft(session, roomCode, hostToken, pollId);
  }

  /// Host orders the saved drafts: [pollIds] names every draft of the room
  /// exactly once, in the order [startNextPoll] should start them.
  ///
  /// Errors: `invalidInput` (a draft is missing, repeated or unknown),
  /// `roomNotFound`, `roomEnded`, `unauthorized`, `forbidden`.
  Future<List<PollInfo>> reorderDraftPolls(
    Session session,
    String roomCode,
    String hostToken,
    List<int> pollIds,
  ) {
    RateLimit.byToken(session, Limits.host, hostToken);
    return PollService.reorderDrafts(session, roomCode, hostToken, pollIds);
  }

  /// Host starts a draft poll: it becomes `active` and the room `live`.
  /// One poll runs at a time: a poll that is still running is closed first
  /// (`pollClosed` is sent for it).
  ///
  /// [durationSeconds] (10-3600) adds a timer that starts now; leave it out
  /// to use the timer saved with the draft, if any.
  ///
  /// Errors: `invalidInput` (duration), `roomNotFound`, `roomEnded`,
  /// `pollNotFound` (not in this room), `invalidPollTransition` (not a
  /// draft), `unauthorized`, `forbidden`.
  Future<PollInfo> startPoll(
    Session session,
    String roomCode,
    String hostToken,
    int pollId, {
    int? durationSeconds,
  }) {
    RateLimit.byToken(session, Limits.host, hostToken);
    return PollService.start(
      session,
      roomCode,
      hostToken,
      pollId,
      durationSeconds: durationSeconds,
    );
  }

  /// Host moves on to the next saved draft (first in the queue) after
  /// [afterPollId], which must already have been started. The poll still
  /// running, if any, is closed first; earlier results stay as they are.
  ///
  /// Safe to repeat: if a poll was already started after [afterPollId],
  /// that poll is returned and nothing changes.
  ///
  /// Errors: `invalidInput` (duration), `roomNotFound`, `roomEnded`,
  /// `pollNotFound` (not in this room), `invalidPollTransition`
  /// ([afterPollId] is still a draft), `noNextPoll` (no draft left),
  /// `unauthorized`.
  Future<PollInfo> startNextPoll(
    Session session,
    String roomCode,
    String hostToken,
    int afterPollId, {
    int? durationSeconds,
  }) {
    RateLimit.byToken(session, Limits.host, hostToken);
    return PollService.startNext(
      session,
      roomCode,
      hostToken,
      afterPollId,
      durationSeconds: durationSeconds,
    );
  }

  /// Host creates and starts a poll in one step (createPoll + startPoll in
  /// one transaction). Same input rules and errors as those two.
  Future<PollInfo> launchPoll(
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
  }) {
    RateLimit.byToken(session, Limits.host, hostToken);
    return PollService.launch(
      session,
      roomCode,
      hostToken,
      question,
      options,
      durationSeconds: durationSeconds,
      kind: kind,
      correctOption: correctOption,
      ratingMin: ratingMin,
      ratingMax: ratingMax,
    );
  }

  /// Host stops voting without revealing: `active` -> `closed`. Results stay
  /// hidden from participants until [revealResults]. Calling it again on a
  /// closed poll just returns it.
  ///
  /// Errors: `roomNotFound`, `roomEnded`, `pollNotFound`,
  /// `invalidPollTransition` (draft or revealed), `unauthorized`, `forbidden`.
  Future<PollInfo> endPoll(
    Session session,
    String roomCode,
    String hostToken,
    int pollId,
  ) {
    RateLimit.byToken(session, Limits.host, hostToken);
    return PollService.end(session, roomCode, hostToken, pollId);
  }

  /// Host pauses the running timer; votes get `votingPaused` until resumed.
  ///
  /// Errors: `invalidPollTransition` (not running, no timer, already
  /// paused), plus the usual room and credential errors.
  Future<PollInfo> pauseTimer(
    Session session,
    String roomCode,
    String hostToken,
    int pollId,
  ) {
    RateLimit.byToken(session, Limits.host, hostToken);
    return PollService.pauseTimer(session, roomCode, hostToken, pollId);
  }

  /// Host resumes a paused timer with the time that was left.
  ///
  /// Errors: `invalidPollTransition` (not paused), plus the usual errors.
  Future<PollInfo> resumeTimer(
    Session session,
    String roomCode,
    String hostToken,
    int pollId,
  ) {
    RateLimit.byToken(session, Limits.host, hostToken);
    return PollService.resumeTimer(session, roomCode, hostToken, pollId);
  }

  /// Host adds a timer (10-3600 seconds, starting now) to a running poll
  /// that has none.
  ///
  /// Errors: `invalidInput`, `invalidPollTransition` (not running or already
  /// timed), plus the usual errors.
  Future<PollInfo> startTimer(
    Session session,
    String roomCode,
    String hostToken,
    int pollId,
    int durationSeconds,
  ) {
    RateLimit.byToken(session, Limits.host, hostToken);
    return PollService.startTimer(
      session,
      roomCode,
      hostToken,
      pollId,
      durationSeconds,
    );
  }

  /// Participant casts their single vote in an active choice, rating or
  /// quiz poll (a quiz answer is not told whether it is right).
  ///
  /// Returns a [VoteReceipt] with the total number of votes only (per-option
  /// counts stay hidden until the host reveals results).
  ///
  /// Errors: `unauthorized`, `forbidden` (host token), `roomNotFound`,
  /// `roomEnded`, `pollNotFound` (not in this room), `pollNotActive`
  /// (draft), `votingClosed` (closed, timer ran out, or revealed),
  /// `votingPaused`, `invalidOption` (option of another poll),
  /// `alreadyVoted`.
  Future<VoteReceipt> submitVote(
    Session session,
    String roomCode,
    String participantToken,
    int pollId,
    int optionId,
  ) {
    RateLimit.byToken(session, Limits.answer, participantToken);
    return VoteService.submit(
      session,
      roomCode,
      participantToken,
      pollId,
      optionId,
    );
  }

  /// Participant answers a multiChoice poll with one or more options. Same
  /// rules as [submitVote]: one answer per person, which cannot be changed.
  ///
  /// Errors: as [submitVote], and `invalidInput` (no option, an option
  /// twice, or not a multiChoice poll).
  Future<VoteReceipt> submitChoices(
    Session session,
    String roomCode,
    String participantToken,
    int pollId,
    List<int> optionIds,
  ) {
    RateLimit.byToken(session, Limits.answer, participantToken);
    return VoteService.submitChoices(
      session,
      roomCode,
      participantToken,
      pollId,
      optionIds,
    );
  }

  /// Participant answers a wordCloud poll with a short text: at most 3
  /// words and 30 characters. It is stored normalised (lower case, single
  /// spaces, no punctuation at either end), so "Pizza!" and "pizza" count
  /// as the same answer.
  ///
  /// Errors: as [submitVote], and `invalidInput` (empty, too long, or not a
  /// wordCloud poll).
  Future<VoteReceipt> submitText(
    Session session,
    String roomCode,
    String participantToken,
    int pollId,
    String text,
  ) {
    RateLimit.byToken(session, Limits.answer, participantToken);
    return VoteService.submitText(
      session,
      roomCode,
      participantToken,
      pollId,
      text,
    );
  }

  /// Host reveals the results of an active or closed poll. Voting ends at
  /// once: votes still in progress are counted, later ones get
  /// `votingClosed`.
  ///
  /// Returns final per-option counts and percentages (one decimal place,
  /// always summing to exactly 100.0 when there is at least one vote).
  ///
  /// Errors: `roomNotFound`, `roomEnded`, `pollNotFound` (not in this room),
  /// `invalidPollTransition` (draft or already revealed), `unauthorized`,
  /// `forbidden`.
  Future<PollResults> revealResults(
    Session session,
    String roomCode,
    String hostToken,
    int pollId,
  ) {
    RateLimit.byToken(session, Limits.host, hostToken);
    return PollService.reveal(session, roomCode, hostToken, pollId);
  }

  /// Results of one poll in this room: option counts, total, percentages.
  ///
  /// Host: any poll (used to rebuild poll history after a reload).
  /// Participant: only a revealed poll, otherwise `forbidden`.
  ///
  /// Errors: `invalidInput`, `roomNotFound`, `pollNotFound`, `unauthorized`,
  /// `forbidden`.
  Future<PollResults> getPollResults(
    Session session,
    String roomCode,
    String token,
    int pollId,
  ) {
    RateLimit.byToken(session, Limits.read, token);
    return PollService.results(session, roomCode, token, pollId);
  }
}
