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

/// Public view of a participant. Contains no credential.
abstract class ParticipantInfo
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ParticipantInfo._({
    required this.participantId,
    required this.nickname,
    required this.joinedAt,
  });

  factory ParticipantInfo({
    required int participantId,
    required String nickname,
    required DateTime joinedAt,
  }) = _ParticipantInfoImpl;

  factory ParticipantInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return ParticipantInfo(
      participantId: jsonSerialization['participantId'] as int,
      nickname: jsonSerialization['nickname'] as String,
      joinedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['joinedAt'],
      ),
    );
  }

  int participantId;

  String nickname;

  DateTime joinedAt;

  /// Returns a shallow copy of this [ParticipantInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ParticipantInfo copyWith({
    int? participantId,
    String? nickname,
    DateTime? joinedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ParticipantInfo',
      'participantId': participantId,
      'nickname': nickname,
      'joinedAt': joinedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ParticipantInfo',
      'participantId': participantId,
      'nickname': nickname,
      'joinedAt': joinedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ParticipantInfoImpl extends ParticipantInfo {
  _ParticipantInfoImpl({
    required int participantId,
    required String nickname,
    required DateTime joinedAt,
  }) : super._(
         participantId: participantId,
         nickname: nickname,
         joinedAt: joinedAt,
       );

  /// Returns a shallow copy of this [ParticipantInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ParticipantInfo copyWith({
    int? participantId,
    String? nickname,
    DateTime? joinedAt,
  }) {
    return ParticipantInfo(
      participantId: participantId ?? this.participantId,
      nickname: nickname ?? this.nickname,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}
