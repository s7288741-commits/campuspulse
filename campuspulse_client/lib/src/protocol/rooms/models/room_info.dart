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
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../../rooms/models/room_status.dart' as _imk08ol8;

/// Public view of a room. Safe to send to any member of the room.
abstract class RoomInfo
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RoomInfo._({
    required this.roomId,
    required this.roomCode,
    required this.roomName,
    this.description,
    required this.status,
    required this.createdAt,
    this.endedAt,
    bool? locked,
  }) : locked = locked ?? false;

  factory RoomInfo({
    required int roomId,
    required String roomCode,
    required String roomName,
    String? description,
    required _imk08ol8.RoomStatus status,
    required DateTime createdAt,
    DateTime? endedAt,
    bool? locked,
  }) = _RoomInfoImpl;

  factory RoomInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoomInfo(
      roomId: jsonSerialization['roomId'] as int,
      roomCode: jsonSerialization['roomCode'] as String,
      roomName: jsonSerialization['roomName'] as String,
      description: jsonSerialization['description'] as String?,
      status: _imk08ol8.RoomStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      endedAt: jsonSerialization['endedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['endedAt']),
      locked: jsonSerialization['locked'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['locked']),
    );
  }

  int roomId;

  String roomCode;

  String roomName;

  String? description;

  _imk08ol8.RoomStatus status;

  DateTime createdAt;

  DateTime? endedAt;

  bool locked;

  /// Returns a shallow copy of this [RoomInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RoomInfo copyWith({
    int? roomId,
    String? roomCode,
    String? roomName,
    String? description,
    _imk08ol8.RoomStatus? status,
    DateTime? createdAt,
    DateTime? endedAt = const _isc.$UndefinedDateTime(),
    bool? locked,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoomInfo',
      'roomId': roomId,
      'roomCode': roomCode,
      'roomName': roomName,
      if (description != null) 'description': description,
      'status': status.toJson(),
      'createdAt': createdAt.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
      'locked': locked,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoomInfo',
      'roomId': roomId,
      'roomCode': roomCode,
      'roomName': roomName,
      if (description != null) 'description': description,
      'status': status.toJson(),
      'createdAt': createdAt.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
      'locked': locked,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RoomInfoImpl extends RoomInfo {
  _RoomInfoImpl({
    required int roomId,
    required String roomCode,
    required String roomName,
    String? description,
    required _imk08ol8.RoomStatus status,
    required DateTime createdAt,
    DateTime? endedAt,
    bool? locked,
  }) : super._(
         roomId: roomId,
         roomCode: roomCode,
         roomName: roomName,
         description: description,
         status: status,
         createdAt: createdAt,
         endedAt: endedAt,
         locked: locked,
       );

  /// Returns a shallow copy of this [RoomInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RoomInfo copyWith({
    int? roomId,
    String? roomCode,
    String? roomName,
    Object? description = _Undefined,
    _imk08ol8.RoomStatus? status,
    DateTime? createdAt,
    DateTime? endedAt = const _isc.$UndefinedDateTime(),
    bool? locked,
  }) {
    return RoomInfo(
      roomId: roomId ?? this.roomId,
      roomCode: roomCode ?? this.roomCode,
      roomName: roomName ?? this.roomName,
      description: description is String? ? description : this.description,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      endedAt: endedAt is _isc.UndefinedSentinel ? this.endedAt : endedAt,
      locked: locked ?? this.locked,
    );
  }
}
