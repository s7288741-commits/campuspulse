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
import '../../polls/models/poll_option_info.dart' as _id298mjc;
import '../../polls/models/poll_status.dart' as _igde4y22;

/// Public view of a poll with its options in display order.
abstract class PollInfo
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PollInfo._({
    required this.pollId,
    required this.question,
    required this.status,
    required this.options,
    required this.createdAt,
    this.startedAt,
    this.revealedAt,
  });

  factory PollInfo({
    required int pollId,
    required String question,
    required _igde4y22.PollStatus status,
    required List<_id298mjc.PollOptionInfo> options,
    required DateTime createdAt,
    DateTime? startedAt,
    DateTime? revealedAt,
  }) = _PollInfoImpl;

  factory PollInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return PollInfo(
      pollId: jsonSerialization['pollId'] as int,
      question: jsonSerialization['question'] as String,
      status: _igde4y22.PollStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      options: _ios9a6x4.Protocol().deserialize<List<_id298mjc.PollOptionInfo>>(
        jsonSerialization['options'],
      ),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      startedAt: jsonSerialization['startedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['startedAt']),
      revealedAt: jsonSerialization['revealedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['revealedAt'],
            ),
    );
  }

  int pollId;

  String question;

  _igde4y22.PollStatus status;

  List<_id298mjc.PollOptionInfo> options;

  DateTime createdAt;

  DateTime? startedAt;

  DateTime? revealedAt;

  /// Returns a shallow copy of this [PollInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PollInfo copyWith({
    int? pollId,
    String? question,
    _igde4y22.PollStatus? status,
    List<_id298mjc.PollOptionInfo>? options,
    DateTime? createdAt,
    DateTime? startedAt = const _isc.$UndefinedDateTime(),
    DateTime? revealedAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PollInfo',
      'pollId': pollId,
      'question': question,
      'status': status.toJson(),
      'options': options.toJson(valueToJson: (v) => v.toJson()),
      'createdAt': createdAt.toJson(),
      if (startedAt != null) 'startedAt': startedAt?.toJson(),
      if (revealedAt != null) 'revealedAt': revealedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PollInfo',
      'pollId': pollId,
      'question': question,
      'status': status.toJson(),
      'options': options.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'createdAt': createdAt.toJson(),
      if (startedAt != null) 'startedAt': startedAt?.toJson(),
      if (revealedAt != null) 'revealedAt': revealedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PollInfoImpl extends PollInfo {
  _PollInfoImpl({
    required int pollId,
    required String question,
    required _igde4y22.PollStatus status,
    required List<_id298mjc.PollOptionInfo> options,
    required DateTime createdAt,
    DateTime? startedAt,
    DateTime? revealedAt,
  }) : super._(
         pollId: pollId,
         question: question,
         status: status,
         options: options,
         createdAt: createdAt,
         startedAt: startedAt,
         revealedAt: revealedAt,
       );

  /// Returns a shallow copy of this [PollInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PollInfo copyWith({
    int? pollId,
    String? question,
    _igde4y22.PollStatus? status,
    List<_id298mjc.PollOptionInfo>? options,
    DateTime? createdAt,
    DateTime? startedAt = const _isc.$UndefinedDateTime(),
    DateTime? revealedAt = const _isc.$UndefinedDateTime(),
  }) {
    return PollInfo(
      pollId: pollId ?? this.pollId,
      question: question ?? this.question,
      status: status ?? this.status,
      options: options ?? this.options.map((e0) => e0.copyWith()).toList(),
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt is _isc.UndefinedSentinel
          ? this.startedAt
          : startedAt,
      revealedAt: revealedAt is _isc.UndefinedSentinel
          ? this.revealedAt
          : revealedAt,
    );
  }
}
