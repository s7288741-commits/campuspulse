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

/// Result of joinRoom. [participantToken] is shown exactly once: the app
/// must store it locally to vote and to reconnect.
abstract class JoinResult
    implements _is.SerializableModel, _is.ProtocolSerialization {
  JoinResult._({
    required this.participantToken,
    required this.participantId,
    required this.state,
  });

  factory JoinResult({
    required String participantToken,
    required int participantId,
    required _i67d7qma.RoomState state,
  }) = _JoinResultImpl;

  factory JoinResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return JoinResult(
      participantToken: jsonSerialization['participantToken'] as String,
      participantId: jsonSerialization['participantId'] as int,
      state: _i3yc8a0r.Protocol().deserialize<_i67d7qma.RoomState>(
        jsonSerialization['state'],
      ),
    );
  }

  String participantToken;

  int participantId;

  _i67d7qma.RoomState state;

  /// Returns a shallow copy of this [JoinResult]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  JoinResult copyWith({
    String? participantToken,
    int? participantId,
    _i67d7qma.RoomState? state,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'JoinResult',
      'participantToken': participantToken,
      'participantId': participantId,
      'state': state.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'JoinResult',
      'participantToken': participantToken,
      'participantId': participantId,
      'state': state.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _JoinResultImpl extends JoinResult {
  _JoinResultImpl({
    required String participantToken,
    required int participantId,
    required _i67d7qma.RoomState state,
  }) : super._(
         participantToken: participantToken,
         participantId: participantId,
         state: state,
       );

  /// Returns a shallow copy of this [JoinResult]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  JoinResult copyWith({
    String? participantToken,
    int? participantId,
    _i67d7qma.RoomState? state,
  }) {
    return JoinResult(
      participantToken: participantToken ?? this.participantToken,
      participantId: participantId ?? this.participantId,
      state: state ?? this.state.copyWith(),
    );
  }
}
