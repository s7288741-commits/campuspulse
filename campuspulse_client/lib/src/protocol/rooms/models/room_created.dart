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
import '../../rooms/models/room_state.dart' as _i67d7qma;

/// Result of createRoom. [hostToken] is shown exactly once: the host app
/// must store it locally (it is the only proof of being the host).
abstract class RoomCreated
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RoomCreated._({
    required this.hostToken,
    required this.state,
  });

  factory RoomCreated({
    required String hostToken,
    required _i67d7qma.RoomState state,
  }) = _RoomCreatedImpl;

  factory RoomCreated.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoomCreated(
      hostToken: jsonSerialization['hostToken'] as String,
      state: _ios9a6x4.Protocol().deserialize<_i67d7qma.RoomState>(
        jsonSerialization['state'],
      ),
    );
  }

  String hostToken;

  _i67d7qma.RoomState state;

  /// Returns a shallow copy of this [RoomCreated]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RoomCreated copyWith({
    String? hostToken,
    _i67d7qma.RoomState? state,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoomCreated',
      'hostToken': hostToken,
      'state': state.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoomCreated',
      'hostToken': hostToken,
      'state': state.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _RoomCreatedImpl extends RoomCreated {
  _RoomCreatedImpl({
    required String hostToken,
    required _i67d7qma.RoomState state,
  }) : super._(
         hostToken: hostToken,
         state: state,
       );

  /// Returns a shallow copy of this [RoomCreated]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RoomCreated copyWith({
    String? hostToken,
    _i67d7qma.RoomState? state,
  }) {
    return RoomCreated(
      hostToken: hostToken ?? this.hostToken,
      state: state ?? this.state.copyWith(),
    );
  }
}
