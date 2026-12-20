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
import '../../realtime/models/room_event.dart' as _ihyfom77;

/// Internal message posted to a room's channel (never sent to clients as
/// is). Each stream subscriber forwards the version for its role, so host-only
/// data never reaches participants. A null version means "nothing to send".
abstract class RoomBroadcast
    implements _is.SerializableModel, _is.ProtocolSerialization {
  RoomBroadcast._({
    this.publicEvent,
    this.hostEvent,
    this.authorParticipantId,
    this.authorEvent,
  });

  factory RoomBroadcast({
    _ihyfom77.RoomEvent? publicEvent,
    _ihyfom77.RoomEvent? hostEvent,
    int? authorParticipantId,
    _ihyfom77.RoomEvent? authorEvent,
  }) = _RoomBroadcastImpl;

  factory RoomBroadcast.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoomBroadcast(
      publicEvent: jsonSerialization['publicEvent'] == null
          ? null
          : _i3yc8a0r.Protocol().deserialize<_ihyfom77.RoomEvent>(
              jsonSerialization['publicEvent'],
            ),
      hostEvent: jsonSerialization['hostEvent'] == null
          ? null
          : _i3yc8a0r.Protocol().deserialize<_ihyfom77.RoomEvent>(
              jsonSerialization['hostEvent'],
            ),
      authorParticipantId: jsonSerialization['authorParticipantId'] as int?,
      authorEvent: jsonSerialization['authorEvent'] == null
          ? null
          : _i3yc8a0r.Protocol().deserialize<_ihyfom77.RoomEvent>(
              jsonSerialization['authorEvent'],
            ),
    );
  }

  _ihyfom77.RoomEvent? publicEvent;

  _ihyfom77.RoomEvent? hostEvent;

  /// Optional version for one participant (the author of a question).
  /// That participant gets it instead of publicEvent.
  int? authorParticipantId;

  _ihyfom77.RoomEvent? authorEvent;

  /// Returns a shallow copy of this [RoomBroadcast]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RoomBroadcast copyWith({
    _ihyfom77.RoomEvent? publicEvent =
        const _UndefinedRoomBroadcast$publicEvent(),
    _ihyfom77.RoomEvent? hostEvent =
        const _UndefinedRoomBroadcast$publicEvent(),
    int? authorParticipantId,
    _ihyfom77.RoomEvent? authorEvent =
        const _UndefinedRoomBroadcast$publicEvent(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoomBroadcast',
      if (publicEvent != null) 'publicEvent': publicEvent?.toJson(),
      if (hostEvent != null) 'hostEvent': hostEvent?.toJson(),
      if (authorParticipantId != null)
        'authorParticipantId': authorParticipantId,
      if (authorEvent != null) 'authorEvent': authorEvent?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedRoomBroadcast$publicEvent extends _is.UndefinedSentinel
    implements _ihyfom77.RoomEvent {
  const _UndefinedRoomBroadcast$publicEvent();
}

class _RoomBroadcastImpl extends RoomBroadcast {
  _RoomBroadcastImpl({
    _ihyfom77.RoomEvent? publicEvent,
    _ihyfom77.RoomEvent? hostEvent,
    int? authorParticipantId,
    _ihyfom77.RoomEvent? authorEvent,
  }) : super._(
         publicEvent: publicEvent,
         hostEvent: hostEvent,
         authorParticipantId: authorParticipantId,
         authorEvent: authorEvent,
       );

  /// Returns a shallow copy of this [RoomBroadcast]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RoomBroadcast copyWith({
    _ihyfom77.RoomEvent? publicEvent =
        const _UndefinedRoomBroadcast$publicEvent(),
    _ihyfom77.RoomEvent? hostEvent =
        const _UndefinedRoomBroadcast$publicEvent(),
    Object? authorParticipantId = _Undefined,
    _ihyfom77.RoomEvent? authorEvent =
        const _UndefinedRoomBroadcast$publicEvent(),
  }) {
    return RoomBroadcast(
      publicEvent: publicEvent is _is.UndefinedSentinel
          ? this.publicEvent?.copyWith()
          : publicEvent,
      hostEvent: hostEvent is _is.UndefinedSentinel
          ? this.hostEvent?.copyWith()
          : hostEvent,
      authorParticipantId: authorParticipantId is int?
          ? authorParticipantId
          : this.authorParticipantId,
      authorEvent: authorEvent is _is.UndefinedSentinel
          ? this.authorEvent?.copyWith()
          : authorEvent,
    );
  }
}
