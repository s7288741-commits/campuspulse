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
import '../../results/models/poll_results.dart' as _iac4hfcn;
import '../../rooms/models/participant_info.dart' as _iq4vo69h;
import '../../rooms/models/room_info.dart' as _i3q8bv8x;
import '../../rooms/models/viewer_role.dart' as _ip6pzjmp;

/// Everything a client needs to (re)draw the room screen, read from
/// PostgreSQL. Returned by joinRoom / getRoomState; clients call
/// getRoomState on start-up, reconnect, or whenever they may have missed
/// stream events.
abstract class RoomState
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RoomState._({
    required this.room,
    required this.viewerRole,
    this.viewerParticipantId,
    required this.participants,
    this.currentPoll,
    this.polls,
    this.currentPollTotalVotes,
    this.viewerVoteOptionId,
    bool? viewerAnswered,
    this.viewerVoteOptionIds,
    this.viewerVoteText,
    this.currentPollResults,
    required this.questions,
  }) : viewerAnswered = viewerAnswered ?? false;

  factory RoomState({
    required _i3q8bv8x.RoomInfo room,
    required _ip6pzjmp.ViewerRole viewerRole,
    int? viewerParticipantId,
    required List<_iq4vo69h.ParticipantInfo> participants,
    _i396hcqo.PollInfo? currentPoll,
    List<_i396hcqo.PollInfo>? polls,
    int? currentPollTotalVotes,
    int? viewerVoteOptionId,
    bool? viewerAnswered,
    List<int>? viewerVoteOptionIds,
    String? viewerVoteText,
    _iac4hfcn.PollResults? currentPollResults,
    required List<_iib9vace.QuestionInfo> questions,
  }) = _RoomStateImpl;

  factory RoomState.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoomState(
      room: _ios9a6x4.Protocol().deserialize<_i3q8bv8x.RoomInfo>(
        jsonSerialization['room'],
      ),
      viewerRole: _ip6pzjmp.ViewerRole.fromJson(
        (jsonSerialization['viewerRole'] as String),
      ),
      viewerParticipantId: jsonSerialization['viewerParticipantId'] as int?,
      participants: _ios9a6x4.Protocol()
          .deserialize<List<_iq4vo69h.ParticipantInfo>>(
            jsonSerialization['participants'],
          ),
      currentPoll: jsonSerialization['currentPoll'] == null
          ? null
          : _ios9a6x4.Protocol().deserialize<_i396hcqo.PollInfo>(
              jsonSerialization['currentPoll'],
            ),
      polls: jsonSerialization['polls'] == null
          ? null
          : _ios9a6x4.Protocol().deserialize<List<_i396hcqo.PollInfo>>(
              jsonSerialization['polls'],
            ),
      currentPollTotalVotes: jsonSerialization['currentPollTotalVotes'] as int?,
      viewerVoteOptionId: jsonSerialization['viewerVoteOptionId'] as int?,
      viewerAnswered: jsonSerialization['viewerAnswered'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['viewerAnswered'],
            ),
      viewerVoteOptionIds: jsonSerialization['viewerVoteOptionIds'] == null
          ? null
          : _ios9a6x4.Protocol().deserialize<List<int>>(
              jsonSerialization['viewerVoteOptionIds'],
            ),
      viewerVoteText: jsonSerialization['viewerVoteText'] as String?,
      currentPollResults: jsonSerialization['currentPollResults'] == null
          ? null
          : _ios9a6x4.Protocol().deserialize<_iac4hfcn.PollResults>(
              jsonSerialization['currentPollResults'],
            ),
      questions: _ios9a6x4.Protocol().deserialize<List<_iib9vace.QuestionInfo>>(
        jsonSerialization['questions'],
      ),
    );
  }

  _i3q8bv8x.RoomInfo room;

  /// Role of the caller, derived from their token (never from the client).
  _ip6pzjmp.ViewerRole viewerRole;

  /// The caller's own participant id; null when the caller is the host.
  int? viewerParticipantId;

  /// Participants ordered by join time.
  List<_iq4vo69h.ParticipantInfo> participants;

  /// The poll everyone should be looking at: the active poll if there is
  /// one, otherwise the most recently revealed poll, otherwise null.
  /// Never a draft (drafts would reveal upcoming questions).
  _i396hcqo.PollInfo? currentPoll;

  /// Host only: every poll in the room, oldest first, drafts included.
  /// Always null for participants.
  List<_i396hcqo.PollInfo>? polls;

  /// Number of votes cast in currentPoll (null when there is no current poll).
  int? currentPollTotalVotes;

  /// The option the caller voted for in currentPoll; null if they have not
  /// voted, or if the caller is the host.
  int? viewerVoteOptionId;

  /// True once the caller has answered currentPoll (any kind of poll).
  bool viewerAnswered;

  /// multiChoice: the options the caller picked in currentPoll.
  List<int>? viewerVoteOptionIds;

  /// wordCloud: the caller's answer in currentPoll, as stored.
  String? viewerVoteText;

  /// Results of currentPoll. Participants: only once it is revealed.
  /// Host: always (live counts while voting). Null when there is no poll.
  _iac4hfcn.PollResults? currentPollResults;

  /// Questions the caller may see (host: all), pinned first, then most
  /// upvoted, then oldest.
  List<_iib9vace.QuestionInfo> questions;

  /// Returns a shallow copy of this [RoomState]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RoomState copyWith({
    _i3q8bv8x.RoomInfo? room,
    _ip6pzjmp.ViewerRole? viewerRole,
    int? viewerParticipantId,
    List<_iq4vo69h.ParticipantInfo>? participants,
    _i396hcqo.PollInfo? currentPoll = const _UndefinedRoomState$currentPoll(),
    List<_i396hcqo.PollInfo>? polls =
        const _isc.$UndefinedList<_i396hcqo.PollInfo>(),
    int? currentPollTotalVotes,
    int? viewerVoteOptionId,
    bool? viewerAnswered,
    List<int>? viewerVoteOptionIds = const _isc.$UndefinedList<int>(),
    String? viewerVoteText,
    _iac4hfcn.PollResults? currentPollResults =
        const _UndefinedRoomState$currentPollResults(),
    List<_iib9vace.QuestionInfo>? questions,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoomState',
      'room': room.toJson(),
      'viewerRole': viewerRole.toJson(),
      if (viewerParticipantId != null)
        'viewerParticipantId': viewerParticipantId,
      'participants': participants.toJson(valueToJson: (v) => v.toJson()),
      if (currentPoll != null) 'currentPoll': currentPoll?.toJson(),
      if (polls != null) 'polls': polls?.toJson(valueToJson: (v) => v.toJson()),
      if (currentPollTotalVotes != null)
        'currentPollTotalVotes': currentPollTotalVotes,
      if (viewerVoteOptionId != null) 'viewerVoteOptionId': viewerVoteOptionId,
      'viewerAnswered': viewerAnswered,
      if (viewerVoteOptionIds != null)
        'viewerVoteOptionIds': viewerVoteOptionIds?.toJson(),
      if (viewerVoteText != null) 'viewerVoteText': viewerVoteText,
      if (currentPollResults != null)
        'currentPollResults': currentPollResults?.toJson(),
      'questions': questions.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoomState',
      'room': room.toJsonForProtocol(),
      'viewerRole': viewerRole.toJson(),
      if (viewerParticipantId != null)
        'viewerParticipantId': viewerParticipantId,
      'participants': participants.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      if (currentPoll != null) 'currentPoll': currentPoll?.toJsonForProtocol(),
      if (polls != null)
        'polls': polls?.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (currentPollTotalVotes != null)
        'currentPollTotalVotes': currentPollTotalVotes,
      if (viewerVoteOptionId != null) 'viewerVoteOptionId': viewerVoteOptionId,
      'viewerAnswered': viewerAnswered,
      if (viewerVoteOptionIds != null)
        'viewerVoteOptionIds': viewerVoteOptionIds?.toJson(),
      if (viewerVoteText != null) 'viewerVoteText': viewerVoteText,
      if (currentPollResults != null)
        'currentPollResults': currentPollResults?.toJsonForProtocol(),
      'questions': questions.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedRoomState$currentPoll extends _isc.UndefinedSentinel
    implements _i396hcqo.PollInfo {
  const _UndefinedRoomState$currentPoll();
}

class _UndefinedRoomState$currentPollResults extends _isc.UndefinedSentinel
    implements _iac4hfcn.PollResults {
  const _UndefinedRoomState$currentPollResults();
}

class _RoomStateImpl extends RoomState {
  _RoomStateImpl({
    required _i3q8bv8x.RoomInfo room,
    required _ip6pzjmp.ViewerRole viewerRole,
    int? viewerParticipantId,
    required List<_iq4vo69h.ParticipantInfo> participants,
    _i396hcqo.PollInfo? currentPoll,
    List<_i396hcqo.PollInfo>? polls,
    int? currentPollTotalVotes,
    int? viewerVoteOptionId,
    bool? viewerAnswered,
    List<int>? viewerVoteOptionIds,
    String? viewerVoteText,
    _iac4hfcn.PollResults? currentPollResults,
    required List<_iib9vace.QuestionInfo> questions,
  }) : super._(
         room: room,
         viewerRole: viewerRole,
         viewerParticipantId: viewerParticipantId,
         participants: participants,
         currentPoll: currentPoll,
         polls: polls,
         currentPollTotalVotes: currentPollTotalVotes,
         viewerVoteOptionId: viewerVoteOptionId,
         viewerAnswered: viewerAnswered,
         viewerVoteOptionIds: viewerVoteOptionIds,
         viewerVoteText: viewerVoteText,
         currentPollResults: currentPollResults,
         questions: questions,
       );

  /// Returns a shallow copy of this [RoomState]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RoomState copyWith({
    _i3q8bv8x.RoomInfo? room,
    _ip6pzjmp.ViewerRole? viewerRole,
    Object? viewerParticipantId = _Undefined,
    List<_iq4vo69h.ParticipantInfo>? participants,
    _i396hcqo.PollInfo? currentPoll = const _UndefinedRoomState$currentPoll(),
    List<_i396hcqo.PollInfo>? polls =
        const _isc.$UndefinedList<_i396hcqo.PollInfo>(),
    Object? currentPollTotalVotes = _Undefined,
    Object? viewerVoteOptionId = _Undefined,
    bool? viewerAnswered,
    List<int>? viewerVoteOptionIds = const _isc.$UndefinedList<int>(),
    Object? viewerVoteText = _Undefined,
    _iac4hfcn.PollResults? currentPollResults =
        const _UndefinedRoomState$currentPollResults(),
    List<_iib9vace.QuestionInfo>? questions,
  }) {
    return RoomState(
      room: room ?? this.room.copyWith(),
      viewerRole: viewerRole ?? this.viewerRole,
      viewerParticipantId: viewerParticipantId is int?
          ? viewerParticipantId
          : this.viewerParticipantId,
      participants:
          participants ?? this.participants.map((e0) => e0.copyWith()).toList(),
      currentPoll: currentPoll is _isc.UndefinedSentinel
          ? this.currentPoll?.copyWith()
          : currentPoll,
      polls: polls is _isc.UndefinedSentinel
          ? this.polls?.map((e0) => e0.copyWith()).toList()
          : polls,
      currentPollTotalVotes: currentPollTotalVotes is int?
          ? currentPollTotalVotes
          : this.currentPollTotalVotes,
      viewerVoteOptionId: viewerVoteOptionId is int?
          ? viewerVoteOptionId
          : this.viewerVoteOptionId,
      viewerAnswered: viewerAnswered ?? this.viewerAnswered,
      viewerVoteOptionIds: viewerVoteOptionIds is _isc.UndefinedSentinel
          ? this.viewerVoteOptionIds?.map((e0) => e0).toList()
          : viewerVoteOptionIds,
      viewerVoteText: viewerVoteText is String?
          ? viewerVoteText
          : this.viewerVoteText,
      currentPollResults: currentPollResults is _isc.UndefinedSentinel
          ? this.currentPollResults?.copyWith()
          : currentPollResults,
      questions:
          questions ?? this.questions.map((e0) => e0.copyWith()).toList(),
    );
  }
}
