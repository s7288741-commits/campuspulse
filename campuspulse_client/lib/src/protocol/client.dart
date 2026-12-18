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
import 'package:campuspulse_client/src/protocol/rooms/models/join_result.dart'
    as _icvnpqia;
import 'package:campuspulse_client/src/protocol/rooms/models/room_created.dart'
    as _iisujq0u;
import 'package:campuspulse_client/src/protocol/rooms/models/room_state.dart'
    as _ir4z6bl1;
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

  late final EndpointRoom room = EndpointRoom(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'greeting': greeting,
    'room': room,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
