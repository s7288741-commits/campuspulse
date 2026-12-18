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
import 'package:campuspulse_server/src/generated/protocol.dart' as _i3yc8a0r;
import 'package:serverpod/serverpod.dart' as _is;
import '../../rooms/models/room_state.dart' as _i67d7qma;

/// Result of createRoom. [hostToken] is shown exactly once: the host app
/// must store it locally (it is the only proof of being the host).
abstract class RoomCreated
    implements _is.SerializableModel, _is.ProtocolSerialization {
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
      state: _i3yc8a0r.Protocol().deserialize<_i67d7qma.RoomState>(
        jsonSerialization['state'],
      ),
    );
  }

  String hostToken;

  _i67d7qma.RoomState state;

  /// Returns a shallow copy of this [RoomCreated]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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
