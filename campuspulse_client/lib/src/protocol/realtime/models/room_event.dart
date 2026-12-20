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
import 'package:campuspulse_client/src/protocol/protocol.dart' as _ios9a6x4;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../../polls/models/poll_info.dart' as _i396hcqo;
import '../../qa/models/question_info.dart' as _iib9vace;
import '../../realtime/models/room_event_type.dart' as _i6u57npy;
import '../../results/models/poll_results.dart' as _iac4hfcn;
import '../../rooms/models/participant_info.dart' as _iq4vo69h;
import '../../rooms/models/room_info.dart' as _i3q8bv8x;
import '../../rooms/models/room_state.dart' as _i67d7qma;

/// One real-time update on `room.streamRoom`. Which optional fields are set
/// depends on [type]. Values are absolute (e.g. "total is 12", never "+1"),
/// so receiving an event twice or after a snapshot is harmless.
abstract class RoomEvent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RoomEvent._({
    required this.type,
    required this.roomId,
    this.state,
    this.participant,
    this.participantCount,
    this.poll,
    this.pollId,
    this.totalVotes,
    this.results,
    this.room,
    this.question,
    this.questionId,
  });

  factory RoomEvent({
    required _i6u57npy.RoomEventType type,
    required int roomId,
    _i67d7qma.RoomState? state,
    _iq4vo69h.ParticipantInfo? participant,
    int? participantCount,
    _i396hcqo.PollInfo? poll,
    int? pollId,
    int? totalVotes,
    _iac4hfcn.PollResults? results,
    _i3q8bv8x.RoomInfo? room,
    _iib9vace.QuestionInfo? question,
    int? questionId,
  }) = _RoomEventImpl;

  factory RoomEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoomEvent(
      type: _i6u57npy.RoomEventType.fromJson(
        (jsonSerialization['type'] as String),
      ),
      roomId: jsonSerialization['roomId'] as int,
      state: jsonSerialization['state'] == null
          ? null
          : _ios9a6x4.Protocol().deserialize<_i67d7qma.RoomState>(
              jsonSerialization['state'],
            ),
      participant: jsonSerialization['participant'] == null
          ? null
          : _ios9a6x4.Protocol().deserialize<_iq4vo69h.ParticipantInfo>(
              jsonSerialization['participant'],
            ),
      participantCount: jsonSerialization['participantCount'] as int?,
      poll: jsonSerialization['poll'] == null
          ? null
          : _ios9a6x4.Protocol().deserialize<_i396hcqo.PollInfo>(
              jsonSerialization['poll'],
            ),
      pollId: jsonSerialization['pollId'] as int?,
      totalVotes: jsonSerialization['totalVotes'] as int?,
      results: jsonSerialization['results'] == null
          ? null
          : _ios9a6x4.Protocol().deserialize<_iac4hfcn.PollResults>(
              jsonSerialization['results'],
            ),
      room: jsonSerialization['room'] == null
          ? null
          : _ios9a6x4.Protocol().deserialize<_i3q8bv8x.RoomInfo>(
              jsonSerialization['room'],
            ),
      question: jsonSerialization['question'] == null
          ? null
          : _ios9a6x4.Protocol().deserialize<_iib9vace.QuestionInfo>(
              jsonSerialization['question'],
            ),
      questionId: jsonSerialization['questionId'] as int?,
    );
  }

  _i6u57npy.RoomEventType type;

  int roomId;

  /// snapshot: full current state.
  _i67d7qma.RoomState? state;

  /// participantJoined: the new participant and the new head count.
  _iq4vo69h.ParticipantInfo? participant;

  int? participantCount;

  /// pollCreated (host only), pollStarted, resultsRevealed: the poll.
  _i396hcqo.PollInfo? poll;

  /// voteCountChanged: which poll and its total.
  int? pollId;

  int? totalVotes;

  /// resultsRevealed: final results. voteCountChanged: live results, sent
  /// to the host only.
  _iac4hfcn.PollResults? results;

  /// roomEnded: the ended room.
  _i3q8bv8x.RoomInfo? room;

  _iib9vace.QuestionInfo? question;

  int? questionId;

  /// Returns a shallow copy of this [RoomEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RoomEvent copyWith({
    _i6u57npy.RoomEventType? type,
    int? roomId,
    _i67d7qma.RoomState? state = const _UndefinedRoomEvent$state(),
    _iq4vo69h.ParticipantInfo? participant =
        const _UndefinedRoomEvent$participant(),
    int? participantCount,
    _i396hcqo.PollInfo? poll = const _UndefinedRoomEvent$poll(),
    int? pollId,
    int? totalVotes,
    _iac4hfcn.PollResults? results = const _UndefinedRoomEvent$results(),
    _i3q8bv8x.RoomInfo? room = const _UndefinedRoomEvent$room(),
    _iib9vace.QuestionInfo? question = const _UndefinedRoomEvent$question(),
    int? questionId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoomEvent',
      'type': type.toJson(),
      'roomId': roomId,
      if (state != null) 'state': state?.toJson(),
      if (participant != null) 'participant': participant?.toJson(),
      if (participantCount != null) 'participantCount': participantCount,
      if (poll != null) 'poll': poll?.toJson(),
      if (pollId != null) 'pollId': pollId,
      if (totalVotes != null) 'totalVotes': totalVotes,
      if (results != null) 'results': results?.toJson(),
      if (room != null) 'room': room?.toJson(),
      if (question != null) 'question': question?.toJson(),
      if (questionId != null) 'questionId': questionId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoomEvent',
      'type': type.toJson(),
      'roomId': roomId,
      if (state != null) 'state': state?.toJsonForProtocol(),
      if (participant != null) 'participant': participant?.toJsonForProtocol(),
      if (participantCount != null) 'participantCount': participantCount,
      if (poll != null) 'poll': poll?.toJsonForProtocol(),
      if (pollId != null) 'pollId': pollId,
      if (totalVotes != null) 'totalVotes': totalVotes,
      if (results != null) 'results': results?.toJsonForProtocol(),
      if (room != null) 'room': room?.toJsonForProtocol(),
      if (question != null) 'question': question?.toJsonForProtocol(),
      if (questionId != null) 'questionId': questionId,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedRoomEvent$state extends _isc.UndefinedSentinel
    implements _i67d7qma.RoomState {
  const _UndefinedRoomEvent$state();
}

class _UndefinedRoomEvent$participant extends _isc.UndefinedSentinel
    implements _iq4vo69h.ParticipantInfo {
  const _UndefinedRoomEvent$participant();
}

class _UndefinedRoomEvent$poll extends _isc.UndefinedSentinel
    implements _i396hcqo.PollInfo {
  const _UndefinedRoomEvent$poll();
}

class _UndefinedRoomEvent$results extends _isc.UndefinedSentinel
    implements _iac4hfcn.PollResults {
  const _UndefinedRoomEvent$results();
}

class _UndefinedRoomEvent$room extends _isc.UndefinedSentinel
    implements _i3q8bv8x.RoomInfo {
  const _UndefinedRoomEvent$room();
}

class _UndefinedRoomEvent$question extends _isc.UndefinedSentinel
    implements _iib9vace.QuestionInfo {
  const _UndefinedRoomEvent$question();
}

class _RoomEventImpl extends RoomEvent {
  _RoomEventImpl({
    required _i6u57npy.RoomEventType type,
    required int roomId,
    _i67d7qma.RoomState? state,
    _iq4vo69h.ParticipantInfo? participant,
    int? participantCount,
    _i396hcqo.PollInfo? poll,
    int? pollId,
    int? totalVotes,
    _iac4hfcn.PollResults? results,
    _i3q8bv8x.RoomInfo? room,
    _iib9vace.QuestionInfo? question,
    int? questionId,
  }) : super._(
         type: type,
         roomId: roomId,
         state: state,
         participant: participant,
         participantCount: participantCount,
         poll: poll,
         pollId: pollId,
         totalVotes: totalVotes,
         results: results,
         room: room,
         question: question,
         questionId: questionId,
       );

  /// Returns a shallow copy of this [RoomEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RoomEvent copyWith({
    _i6u57npy.RoomEventType? type,
    int? roomId,
    _i67d7qma.RoomState? state = const _UndefinedRoomEvent$state(),
    _iq4vo69h.ParticipantInfo? participant =
        const _UndefinedRoomEvent$participant(),
    Object? participantCount = _Undefined,
    _i396hcqo.PollInfo? poll = const _UndefinedRoomEvent$poll(),
    Object? pollId = _Undefined,
    Object? totalVotes = _Undefined,
    _iac4hfcn.PollResults? results = const _UndefinedRoomEvent$results(),
    _i3q8bv8x.RoomInfo? room = const _UndefinedRoomEvent$room(),
    _iib9vace.QuestionInfo? question = const _UndefinedRoomEvent$question(),
    Object? questionId = _Undefined,
  }) {
    return RoomEvent(
      type: type ?? this.type,
      roomId: roomId ?? this.roomId,
      state: state is _isc.UndefinedSentinel ? this.state?.copyWith() : state,
      participant: participant is _isc.UndefinedSentinel
          ? this.participant?.copyWith()
          : participant,
      participantCount: participantCount is int?
          ? participantCount
          : this.participantCount,
      poll: poll is _isc.UndefinedSentinel ? this.poll?.copyWith() : poll,
      pollId: pollId is int? ? pollId : this.pollId,
      totalVotes: totalVotes is int? ? totalVotes : this.totalVotes,
      results: results is _isc.UndefinedSentinel
          ? this.results?.copyWith()
          : results,
      room: room is _isc.UndefinedSentinel ? this.room?.copyWith() : room,
      question: question is _isc.UndefinedSentinel
          ? this.question?.copyWith()
          : question,
      questionId: questionId is int? ? questionId : this.questionId,
    );
  }
}
