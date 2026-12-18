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
import 'package:campuspulse_client/src/protocol/rooms/models/join_result.dart'
    as _icvnpqia;
import 'package:campuspulse_client/src/protocol/rooms/models/room_created.dart'
    as _iisujq0u;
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
  /// Input: question 1-200 characters; 2-6 options, each 1-80 characters,
  /// no duplicates (ignoring case). Options keep the given order.
  ///
  /// Errors: `invalidInput`, `roomNotFound`, `roomEnded`,
  /// `unauthorized` (bad token), `forbidden` (participant token).
  _ida.Future<_ie79a0zp.PollInfo> createPoll(
    String roomCode,
    String hostToken,
    String question,
    List<String> options,
  ) => caller.callServerEndpoint<_ie79a0zp.PollInfo>(
    'poll',
    'createPoll',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
      'question': question,
      'options': options,
    },
  );

  /// Host starts a draft poll: it becomes `active` and the room `live`.
  /// Only one poll per room can be active at a time.
  ///
  /// Errors: `roomNotFound`, `roomEnded`, `pollNotFound` (not in this room),
  /// `invalidPollTransition` (not a draft, or another poll is active),
  /// `unauthorized`, `forbidden`.
  _ida.Future<_ie79a0zp.PollInfo> startPoll(
    String roomCode,
    String hostToken,
    int pollId,
  ) => caller.callServerEndpoint<_ie79a0zp.PollInfo>(
    'poll',
    'startPoll',
    {
      'roomCode': roomCode,
      'hostToken': hostToken,
      'pollId': pollId,
    },
  );

  /// Participant casts their single vote in an active poll.
  ///
  /// Returns a [VoteReceipt] with the total number of votes only (per-option
  /// counts stay hidden until the host reveals results).
  ///
  /// Errors: `unauthorized`, `forbidden` (host token), `roomNotFound`,
  /// `roomEnded`, `pollNotFound` (not in this room), `pollNotActive`,
  /// `invalidOption` (option of another poll), `alreadyVoted`.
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
  /// Errors: `invalidInput` (name empty or over 60 characters).
  _ida.Future<_iisujq0u.RoomCreated> createRoom(String roomName) =>
      caller.callServerEndpoint<_iisujq0u.RoomCreated>(
        'room',
        'createRoom',
        {'roomName': roomName},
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

  late final EndpointRoom room = EndpointRoom(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'greeting': greeting,
    'poll': poll,
    'room': room,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
