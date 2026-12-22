/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:campuspulse_client/src/protocol/greetings/greeting.dart'
    as _ibpc0vme;
import 'package:campuspulse_client/src/protocol/polls/models/poll_info.dart'
    as _ie79a0zp;
import 'package:campuspulse_client/src/protocol/polls/models/poll_kind.dart'
    as _i93neq5h;
import 'package:campuspulse_client/src/protocol/qa/models/question_action.dart'
    as _ia5q8vnn;
import 'package:campuspulse_client/src/protocol/qa/models/question_info.dart'
    as _ihqgtx5l;
import 'package:campuspulse_client/src/protocol/quiz/models/leaderboard.dart'
    as _i6g1qpee;
import 'package:campuspulse_client/src/protocol/realtime/models/room_event.dart'
    as _ifzntme6;
import 'package:campuspulse_client/src/protocol/report/models/csv_file.dart'
    as _ifagvm5a;
import 'package:campuspulse_client/src/protocol/report/models/room_analytics.dart'
    as _ivi6vkzk;
import 'package:campuspulse_client/src/protocol/results/models/poll_results.dart'
    as _i7fxvpef;
import 'package:campuspulse_client/src/protocol/rooms/models/join_result.dart'
    as _icvnpqia;
import 'package:campuspulse_client/src/protocol/rooms/models/room_created.dart'
    as _iisujq0u;
import 'package:campuspulse_client/src/protocol/rooms/models/room_info.dart'
    as _ixs2s59c;
import 'package:campuspulse_client/src/protocol/rooms/models/room_state.dart'
    as _ir4z6bl1;
import 'package:campuspulse_client/src/protocol/votes/models/vote_receipt.dart'
    as _iy9kuwdm;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// This is an example endpoint that returns a greeting message through
/// its [hello] method.
/// {@category Endpoint}
class EndpointGreeting extends _isc.EndpointRef {
  EndpointGreeting(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'greeting';

  /// Returns a personalized greeting message: "Hello {name}".
  _ida.Future<_ibpc0vme.Greeting> hello(String name) =>
      caller.callServerEndpoint<_ibpc0vme.Greeting>(
        'greeting',
        'hello',
        {'name': name},
      );
}

/// Poll lifecycle. Called from Flutter as `client.poll.<method>(...)`.
/// {@category Endpoint}
class EndpointPoll extends _isc.EndpointRef {
  EndpointPoll(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'poll';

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
  _ida.Future<_ie79a0zp.PollInfo> createPoll(
    String roomCode,
    String hostToken,
    String question,
    List<String> options, {
    _i93neq5h.PollKind? kind,
    int? correctOption,
    int? ratingMin,
    int? ratingMax,
    int? durationSeconds,
  }) => caller.callServerEndpoint<_ie79a0zp.PollInfo>(
    'poll',
    'createPoll',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
      'question': question,
      'options': options,
      'kind': kind,
      'correctOption': correctOption,
      'ratingMin': ratingMin,
      'ratingMax': ratingMax,
      'durationSeconds': durationSeconds,
    },
  );

  /// Host rewrites a saved draft. Input rules as [createPoll]; the draft
  /// keeps its place in the queue, and leaving out [durationSeconds] makes
  /// it untimed.
  ///
  /// Errors: as [createPoll], plus `pollNotFound` (not in this room) and
  /// `invalidPollTransition` (already started).
  _ida.Future<_ie79a0zp.PollInfo> updateDraftPoll(
    String roomCode,
    String hostToken,
    int pollId,
    String question,
    List<String> options, {
    _i93neq5h.PollKind? kind,
    int? correctOption,
    int? ratingMin,
    int? ratingMax,
    int? durationSeconds,
  }) => caller.callServerEndpoint<_ie79a0zp.PollInfo>(
    'poll',
    'updateDraftPoll',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
      'pollId': pollId,
      'question': question,
      'options': options,
      'kind': kind,
      'correctOption': correctOption,
      'ratingMin': ratingMin,
      'ratingMax': ratingMax,
      'durationSeconds': durationSeconds,
    },
  );

  /// Host deletes a saved draft. Started polls cannot be deleted.
  ///
  /// Errors: `roomNotFound`, `roomEnded`, `pollNotFound`,
  /// `invalidPollTransition` (already started), `unauthorized`, `forbidden`.
  _ida.Future<void> deleteDraftPoll(
    String roomCode,
    String hostToken,
    int pollId,
  ) => caller.callServerEndpoint<void>(
    'poll',
    'deleteDraftPoll',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
      'pollId': pollId,
    },
  );

  /// Host orders the saved drafts: [pollIds] names every draft of the room
  /// exactly once, in the order [startNextPoll] should start them.
  ///
  /// Errors: `invalidInput` (a draft is missing, repeated or unknown),
  /// `roomNotFound`, `roomEnded`, `unauthorized`, `forbidden`.
  _ida.Future<List<_ie79a0zp.PollInfo>> reorderDraftPolls(
    String roomCode,
    String hostToken,
    List<int> pollIds,
  ) => caller.callServerEndpoint<List<_ie79a0zp.PollInfo>>(
    'poll',
    'reorderDraftPolls',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
      'pollIds': pollIds,
    },
  );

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
  _ida.Future<_ie79a0zp.PollInfo> startPoll(
    String roomCode,
    String hostToken,
    int pollId, {
    int? durationSeconds,
  }) => caller.callServerEndpoint<_ie79a0zp.PollInfo>(
    'poll',
    'startPoll',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
      'pollId': pollId,
      'durationSeconds': durationSeconds,
    },
  );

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
  _ida.Future<_ie79a0zp.PollInfo> startNextPoll(
    String roomCode,
    String hostToken,
    int afterPollId, {
    int? durationSeconds,
  }) => caller.callServerEndpoint<_ie79a0zp.PollInfo>(
    'poll',
    'startNextPoll',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
      'afterPollId': afterPollId,
      'durationSeconds': durationSeconds,
    },
  );

  /// Host creates and starts a poll in one step (createPoll + startPoll in
  /// one transaction). Same input rules and errors as those two.
  _ida.Future<_ie79a0zp.PollInfo> launchPoll(
    String roomCode,
    String hostToken,
    String question,
    List<String> options, {
    int? durationSeconds,
    _i93neq5h.PollKind? kind,
    int? correctOption,
    int? ratingMin,
    int? ratingMax,
  }) => caller.callServerEndpoint<_ie79a0zp.PollInfo>(
    'poll',
    'launchPoll',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
      'question': question,
      'options': options,
      'durationSeconds': durationSeconds,
      'kind': kind,
      'correctOption': correctOption,
      'ratingMin': ratingMin,
      'ratingMax': ratingMax,
    },
  );

  /// Host stops voting without revealing: `active` -> `closed`. Results stay
  /// hidden from participants until [revealResults]. Calling it again on a
  /// closed poll just returns it.
  ///
  /// Errors: `roomNotFound`, `roomEnded`, `pollNotFound`,
  /// `invalidPollTransition` (draft or revealed), `unauthorized`, `forbidden`.
  _ida.Future<_ie79a0zp.PollInfo> endPoll(
    String roomCode,
    String hostToken,
    int pollId,
  ) => caller.callServerEndpoint<_ie79a0zp.PollInfo>(
    'poll',
    'endPoll',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
      'pollId': pollId,
    },
  );

  /// Host pauses the running timer; votes get `votingPaused` until resumed.
  ///
  /// Errors: `invalidPollTransition` (not running, no timer, already
  /// paused), plus the usual room and credential errors.
  _ida.Future<_ie79a0zp.PollInfo> pauseTimer(
    String roomCode,
    String hostToken,
    int pollId,
  ) => caller.callServerEndpoint<_ie79a0zp.PollInfo>(
    'poll',
    'pauseTimer',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
      'pollId': pollId,
    },
  );

  /// Host resumes a paused timer with the time that was left.
  ///
  /// Errors: `invalidPollTransition` (not paused), plus the usual errors.
  _ida.Future<_ie79a0zp.PollInfo> resumeTimer(
    String roomCode,
    String hostToken,
    int pollId,
  ) => caller.callServerEndpoint<_ie79a0zp.PollInfo>(
    'poll',
    'resumeTimer',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
      'pollId': pollId,
    },
  );

  /// Host adds a timer (10-3600 seconds, starting now) to a running poll
  /// that has none.
  ///
  /// Errors: `invalidInput`, `invalidPollTransition` (not running or already
  /// timed), plus the usual errors.
  _ida.Future<_ie79a0zp.PollInfo> startTimer(
    String roomCode,
    String hostToken,
    int pollId,
    int durationSeconds,
  ) => caller.callServerEndpoint<_ie79a0zp.PollInfo>(
    'poll',
    'startTimer',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
      'pollId': pollId,
      'durationSeconds': durationSeconds,
    },
  );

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
  _ida.Future<_iy9kuwdm.VoteReceipt> submitVote(
    String roomCode,
    String participantToken,
    int pollId,
    int optionId,
  ) => caller.callServerEndpoint<_iy9kuwdm.VoteReceipt>(
    'poll',
    'submitVote',
    {
      'roomCode': roomCode,
      'participantToken': participantToken,
      'pollId': pollId,
      'optionId': optionId,
    },
  );

  /// Participant answers a multiChoice poll with one or more options. Same
  /// rules as [submitVote]: one answer per person, which cannot be changed.
  ///
  /// Errors: as [submitVote], and `invalidInput` (no option, an option
  /// twice, or not a multiChoice poll).
  _ida.Future<_iy9kuwdm.VoteReceipt> submitChoices(
    String roomCode,
    String participantToken,
    int pollId,
    List<int> optionIds,
  ) => caller.callServerEndpoint<_iy9kuwdm.VoteReceipt>(
    'poll',
    'submitChoices',
    {
      'roomCode': roomCode,
      'participantToken': participantToken,
      'pollId': pollId,
      'optionIds': optionIds,
    },
  );

  /// Participant answers a wordCloud poll with a short text: at most 3
  /// words and 30 characters. It is stored normalised (lower case, single
  /// spaces, no punctuation at either end), so "Pizza!" and "pizza" count
  /// as the same answer.
  ///
  /// Errors: as [submitVote], and `invalidInput` (empty, too long, or not a
  /// wordCloud poll).
  _ida.Future<_iy9kuwdm.VoteReceipt> submitText(
    String roomCode,
    String participantToken,
    int pollId,
    String text,
  ) => caller.callServerEndpoint<_iy9kuwdm.VoteReceipt>(
    'poll',
    'submitText',
    {
      'roomCode': roomCode,
      'participantToken': participantToken,
      'pollId': pollId,
      'text': text,
    },
  );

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
  _ida.Future<_i7fxvpef.PollResults> revealResults(
    String roomCode,
    String hostToken,
    int pollId,
  ) => caller.callServerEndpoint<_i7fxvpef.PollResults>(
    'poll',
    'revealResults',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
      'pollId': pollId,
    },
  );

  /// Results of one poll in this room: option counts, total, percentages.
  ///
  /// Host: any poll (used to rebuild poll history after a reload).
  /// Participant: only a revealed poll, otherwise `forbidden`.
  ///
  /// Errors: `invalidInput`, `roomNotFound`, `pollNotFound`, `unauthorized`,
  /// `forbidden`.
  _ida.Future<_i7fxvpef.PollResults> getPollResults(
    String roomCode,
    String token,
    int pollId,
  ) => caller.callServerEndpoint<_i7fxvpef.PollResults>(
    'poll',
    'getPollResults',
    {
      'roomCode': roomCode,
      'token': token,
      'pollId': pollId,
    },
  );
}

/// Audience Q&A. Called from Flutter as `client.qa.<method>(...)`.
/// {@category Endpoint}
class EndpointQa extends _isc.EndpointRef {
  EndpointQa(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'qa';

  /// Participant asks a question (8-200 characters). It starts `pending`;
  /// only the host and the author see it until the host approves it.
  ///
  /// Errors: `invalidInput`, `duplicateQuestion`, `tooManyPending` (3 already
  /// waiting), `roomEnded`, `roomNotFound`, `unauthorized`, `forbidden`
  /// (host token).
  _ida.Future<_ihqgtx5l.QuestionInfo> submitQuestion(
    String roomCode,
    String participantToken,
    String text,
  ) => caller.callServerEndpoint<_ihqgtx5l.QuestionInfo>(
    'qa',
    'submitQuestion',
    {
      'roomCode': roomCode,
      'participantToken': participantToken,
      'text': text,
    },
  );

  /// Questions the caller may see: the host sees all; a participant sees
  /// approved and answered questions plus their own. Pinned first, then most
  /// upvoted, then oldest. Works in an ended room too.
  ///
  /// Errors: `roomNotFound`, `unauthorized`.
  _ida.Future<List<_ihqgtx5l.QuestionInfo>> listQuestions(
    String roomCode,
    String token,
  ) => caller.callServerEndpoint<List<_ihqgtx5l.QuestionInfo>>(
    'qa',
    'listQuestions',
    {
      'roomCode': roomCode,
      'token': token,
    },
  );

  /// Participant upvotes a public question of someone else, once.
  ///
  /// Errors: `questionNotFound` (also for questions the caller may not see),
  /// `ownQuestion`, `alreadyUpvoted`, `roomEnded`, `unauthorized`,
  /// `forbidden` (host token).
  _ida.Future<_ihqgtx5l.QuestionInfo> upvoteQuestion(
    String roomCode,
    String participantToken,
    int questionId,
  ) => caller.callServerEndpoint<_ihqgtx5l.QuestionInfo>(
    'qa',
    'upvoteQuestion',
    {
      'roomCode': roomCode,
      'participantToken': participantToken,
      'questionId': questionId,
    },
  );

  /// Host moderates a question. See [QuestionAction] for what is allowed.
  ///
  /// Errors: `invalidModeration`, `pinLimitReached`, `questionNotFound`,
  /// `roomEnded`, `unauthorized`, `forbidden`.
  _ida.Future<_ihqgtx5l.QuestionInfo> moderateQuestion(
    String roomCode,
    String hostToken,
    int questionId,
    _ia5q8vnn.QuestionAction action,
  ) => caller.callServerEndpoint<_ihqgtx5l.QuestionInfo>(
    'qa',
    'moderateQuestion',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
      'questionId': questionId,
      'action': action,
    },
  );
}

/// Quiz scores. Called from Flutter as `client.quiz.<method>(...)`.
/// {@category Endpoint}
class EndpointQuiz extends _isc.EndpointRef {
  EndpointQuiz(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'quiz';

  /// The room's quiz leaderboard: points from revealed quiz polls (1 per
  /// right answer), best first; equal points share a rank. Host or any
  /// participant of the room.
  ///
  /// Errors: `roomNotFound`, `unauthorized`.
  _ida.Future<_i6g1qpee.Leaderboard> getLeaderboard(
    String roomCode,
    String token,
  ) => caller.callServerEndpoint<_i6g1qpee.Leaderboard>(
    'quiz',
    'getLeaderboard',
    {
      'roomCode': roomCode,
      'token': token,
    },
  );
}

/// Host-only reports. Called from Flutter as `client.report.<method>(...)`.
/// {@category Endpoint}
class EndpointReport extends _isc.EndpointRef {
  EndpointReport(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'report';

  /// Session analytics from stored rows: who joined, who answered, and each
  /// started poll's response rate.
  ///
  /// Errors: `roomNotFound`, `unauthorized`, `forbidden` (participant token).
  _ida.Future<_ivi6vkzk.RoomAnalytics> getAnalytics(
    String roomCode,
    String hostToken,
  ) => caller.callServerEndpoint<_ivi6vkzk.RoomAnalytics>(
    'report',
    'getAnalytics',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
    },
  );

  /// Every answer in the room as CSV, one row per answer: room id and
  /// code, poll id, number and type, question, nickname, whether the
  /// person is still in the room, the answer, quiz points (empty until a
  /// quiz is revealed) and UTC timestamps.
  ///
  /// Errors: `roomNotFound`, `unauthorized`, `forbidden` (participant token).
  _ida.Future<_ifagvm5a.CsvFile> exportAnswersCsv(
    String roomCode,
    String hostToken,
  ) => caller.callServerEndpoint<_ifagvm5a.CsvFile>(
    'report',
    'exportAnswersCsv',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
    },
  );
}

/// Room lifecycle. Called from Flutter as `client.room.<method>(...)`.
///
/// Every method either returns its result or throws [CampusPulseException]
/// with a [CampusPulseErrorCode]. Credentials (tokens) are passed as plain
/// parameters; Serverpod does not log endpoint parameters.
/// {@category Endpoint}
class EndpointRoom extends _isc.EndpointRef {
  EndpointRoom(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'room';

  /// Creates a room in `waiting` state.
  ///
  /// No credential needed. Returns the room and a **host token**, the only
  /// proof of being the host: store it on the host device.
  ///
  /// [description] is optional (up to 140 characters).
  ///
  /// Errors: `invalidInput` (name empty or over 60 characters, description
  /// over 140, hidden characters).
  _ida.Future<_iisujq0u.RoomCreated> createRoom(
    String roomName, {
    String? description,
  }) => caller.callServerEndpoint<_iisujq0u.RoomCreated>(
    'room',
    'createRoom',
    {
      'roomName': roomName,
      'description': description,
    },
  );

  /// Public facts about a room (name, status) for the join screen, before
  /// joining. No credential needed: the code is the invitation.
  ///
  /// Errors: `invalidInput` (code format), `roomNotFound`.
  _ida.Future<_ixs2s59c.RoomInfo> previewRoom(String roomCode) =>
      caller.callServerEndpoint<_ixs2s59c.RoomInfo>(
        'room',
        'previewRoom',
        {'roomCode': roomCode},
      );

  /// Joins a room as a participant. The room code acts as the invitation.
  ///
  /// Returns a **participant token** (store it: it is needed to vote and to
  /// reconnect) and the current room state.
  ///
  /// Errors: `invalidInput`, `roomNotFound`, `roomEnded`, `nicknameTaken`.
  _ida.Future<_icvnpqia.JoinResult> joinRoom(
    String roomCode,
    String nickname,
  ) => caller.callServerEndpoint<_icvnpqia.JoinResult>(
    'room',
    'joinRoom',
    {
      'roomCode': roomCode,
      'nickname': nickname,
    },
  );

  /// Current room state from the database, for the host or a participant.
  /// Call it on app start, after reconnecting, and after joining late.
  ///
  /// Errors: `invalidInput`, `roomNotFound`, `unauthorized`.
  _ida.Future<_ir4z6bl1.RoomState> getRoomState(
    String roomCode,
    String token,
  ) => caller.callServerEndpoint<_ir4z6bl1.RoomState>(
    'room',
    'getRoomState',
    {
      'roomCode': roomCode,
      'token': token,
    },
  );

  /// Host ends the room. Any active poll is closed and revealed; no further
  /// joins, polls or votes are accepted. Calling it again is harmless.
  ///
  /// Returns the final room state (host view).
  ///
  /// Errors: `roomNotFound`, `unauthorized`, `forbidden`.
  _ida.Future<_ir4z6bl1.RoomState> endRoom(
    String roomCode,
    String hostToken,
  ) => caller.callServerEndpoint<_ir4z6bl1.RoomState>(
    'room',
    'endRoom',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
    },
  );

  /// Live updates for a room, for the host or a participant.
  ///
  /// The first event is always a `snapshot` with the full state; after that,
  /// events arrive as things change. Participants never receive draft polls
  /// or per-option counts before reveal. The stream closes after
  /// `roomEnded`. On reconnect, just call this again: the new snapshot
  /// replaces whatever was missed.
  ///
  /// Errors (before any event): `invalidInput`, `roomNotFound`,
  /// `unauthorized`.
  /// Host only: lock (refuse new joins) or unlock the room. Idempotent.
  /// Errors: `forbidden`, `unauthorized`, `roomNotFound`, `roomEnded`.
  /// Stream: everyone gets `roomUpdated` with the room's new state.
  _ida.Future<_ixs2s59c.RoomInfo> setRoomLock(
    String roomCode,
    String hostToken,
    bool locked,
  ) => caller.callServerEndpoint<_ixs2s59c.RoomInfo>(
    'room',
    'setRoomLock',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
      'locked': locked,
    },
  );

  /// Host only: remove a participant. Their token stops working (calls get
  /// `participantRemoved`), their stream closes, earlier votes stay counted.
  /// Idempotent. Errors: `forbidden`, `unauthorized`, `participantNotFound`.
  /// Stream: everyone gets `participantRemoved` with the new count.
  _ida.Future<_ir4z6bl1.RoomState> removeParticipant(
    String roomCode,
    String hostToken,
    int participantId,
  ) => caller.callServerEndpoint<_ir4z6bl1.RoomState>(
    'room',
    'removeParticipant',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
      'participantId': participantId,
    },
  );

  _ida.Stream<_ifzntme6.RoomEvent> streamRoom(
    String roomCode,
    String token,
  ) =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_ifzntme6.RoomEvent>,
        _ifzntme6.RoomEvent
      >(
        'room',
        'streamRoom',
        {
          'roomCode': roomCode,
          'token': token,
        },
        {},
      );
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointGreeting greeting = EndpointGreeting(this);

  late final EndpointPoll poll = EndpointPoll(this);

  late final EndpointQa qa = EndpointQa(this);

  late final EndpointQuiz quiz = EndpointQuiz(this);

  late final EndpointReport report = EndpointReport(this);

  late final EndpointRoom room = EndpointRoom(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'greeting': greeting,
    'poll': poll,
    'qa': qa,
    'quiz': quiz,
    'report': report,
    'room': room,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
