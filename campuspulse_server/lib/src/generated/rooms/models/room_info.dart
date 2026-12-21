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
import 'package:serverpod/serverpod.dart' as _is;
import '../../rooms/models/room_status.dart' as _imk08ol8;

/// Public view of a room. Safe to send to any member of the room.
abstract class RoomInfo
    implements _is.SerializableModel, _is.ProtocolSerialization {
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
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      endedAt: jsonSerialization['endedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['endedAt']),
      locked: jsonSerialization['locked'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['locked']),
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
  @_is.useResult
  RoomInfo copyWith({
    int? roomId,
    String? roomCode,
    String? roomName,
    String? description,
    _imk08ol8.RoomStatus? status,
    DateTime? createdAt,
    DateTime? endedAt = const _is.$UndefinedDateTime(),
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
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
  @override
  RoomInfo copyWith({
    int? roomId,
    String? roomCode,
    String? roomName,
    Object? description = _Undefined,
    _imk08ol8.RoomStatus? status,
    DateTime? createdAt,
    DateTime? endedAt = const _is.$UndefinedDateTime(),
    bool? locked,
  }) {
    return RoomInfo(
      roomId: roomId ?? this.roomId,
      roomCode: roomCode ?? this.roomCode,
      roomName: roomName ?? this.roomName,
      description: description is String? ? description : this.description,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      endedAt: endedAt is _is.UndefinedSentinel ? this.endedAt : endedAt,
      locked: locked ?? this.locked,
    );
  }
}
