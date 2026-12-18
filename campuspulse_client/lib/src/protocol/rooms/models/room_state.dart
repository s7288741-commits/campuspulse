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
  });

  factory RoomState({
    required _i3q8bv8x.RoomInfo room,
    required _ip6pzjmp.ViewerRole viewerRole,
    int? viewerParticipantId,
    required List<_iq4vo69h.ParticipantInfo> participants,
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
    );
  }

  _i3q8bv8x.RoomInfo room;

  /// Role of the caller, derived from their token (never from the client).
  _ip6pzjmp.ViewerRole viewerRole;

  /// The caller's own participant id; null when the caller is the host.
  int? viewerParticipantId;

  /// Participants ordered by join time.
  List<_iq4vo69h.ParticipantInfo> participants;

  /// Returns a shallow copy of this [RoomState]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RoomState copyWith({
    _i3q8bv8x.RoomInfo? room,
    _ip6pzjmp.ViewerRole? viewerRole,
    int? viewerParticipantId,
    List<_iq4vo69h.ParticipantInfo>? participants,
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
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RoomStateImpl extends RoomState {
  _RoomStateImpl({
    required _i3q8bv8x.RoomInfo room,
    required _ip6pzjmp.ViewerRole viewerRole,
    int? viewerParticipantId,
    required List<_iq4vo69h.ParticipantInfo> participants,
  }) : super._(
         room: room,
         viewerRole: viewerRole,
         viewerParticipantId: viewerParticipantId,
         participants: participants,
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
  }) {
    return RoomState(
      room: room ?? this.room.copyWith(),
      viewerRole: viewerRole ?? this.viewerRole,
      viewerParticipantId: viewerParticipantId is int?
          ? viewerParticipantId
          : this.viewerParticipantId,
      participants:
          participants ?? this.participants.map((e0) => e0.copyWith()).toList(),
    );
  }
}
