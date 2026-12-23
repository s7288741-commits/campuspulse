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
import '../../polls/models/poll_kind.dart' as _ijpvpx87;
import '../../polls/models/poll_option_info.dart' as _id298mjc;
import '../../polls/models/poll_status.dart' as _igde4y22;
import '../../polls/models/poll_timer_info.dart' as _i3gzh4dq;

/// Public view of a poll with its options in display order.
abstract class PollInfo
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PollInfo._({
    required this.pollId,
    required this.question,
    _ijpvpx87.PollKind? kind,
    required this.status,
    required this.options,
    required this.createdAt,
    this.startedAt,
    this.closedAt,
    this.revealedAt,
    required this.eligibleCount,
    int? queuePosition,
    this.timer,
  }) : kind = kind ?? _ijpvpx87.PollKind.choice,
       queuePosition = queuePosition ?? 0;

  factory PollInfo({
    required int pollId,
    required String question,
    _ijpvpx87.PollKind? kind,
    required _igde4y22.PollStatus status,
    required List<_id298mjc.PollOptionInfo> options,
    required DateTime createdAt,
    DateTime? startedAt,
    DateTime? closedAt,
    DateTime? revealedAt,
    required int eligibleCount,
    int? queuePosition,
    _i3gzh4dq.PollTimerInfo? timer,
  }) = _PollInfoImpl;

  factory PollInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return PollInfo(
      pollId: jsonSerialization['pollId'] as int,
      question: jsonSerialization['question'] as String,
      kind: jsonSerialization['kind'] == null
          ? null
          : _ijpvpx87.PollKind.fromJson((jsonSerialization['kind'] as String)),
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
      closedAt: jsonSerialization['closedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['closedAt']),
      revealedAt: jsonSerialization['revealedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['revealedAt'],
            ),
      eligibleCount: jsonSerialization['eligibleCount'] as int,
      queuePosition: jsonSerialization['queuePosition'] as int?,
      timer: jsonSerialization['timer'] == null
          ? null
          : _ios9a6x4.Protocol().deserialize<_i3gzh4dq.PollTimerInfo>(
              jsonSerialization['timer'],
            ),
    );
  }

  int pollId;

  String question;

  _ijpvpx87.PollKind kind;

  /// An active poll whose timer has run out is already shown as closed.
  _igde4y22.PollStatus status;

  List<_id298mjc.PollOptionInfo> options;

  DateTime createdAt;

  DateTime? startedAt;

  DateTime? closedAt;

  DateTime? revealedAt;

  /// Participants in the room when the poll started.
  int eligibleCount;

  /// Draft: place in the host's queue, lowest first (ties: lowest pollId).
  int queuePosition;

  /// Null for an untimed poll. On a draft: the time it will get.
  _i3gzh4dq.PollTimerInfo? timer;

  /// Returns a shallow copy of this [PollInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PollInfo copyWith({
    int? pollId,
    String? question,
    _ijpvpx87.PollKind? kind,
    _igde4y22.PollStatus? status,
    List<_id298mjc.PollOptionInfo>? options,
    DateTime? createdAt,
    DateTime? startedAt = const _isc.$UndefinedDateTime(),
    DateTime? closedAt = const _isc.$UndefinedDateTime(),
    DateTime? revealedAt = const _isc.$UndefinedDateTime(),
    int? eligibleCount,
    int? queuePosition,
    _i3gzh4dq.PollTimerInfo? timer = const _UndefinedPollInfo$timer(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PollInfo',
      'pollId': pollId,
      'question': question,
      'kind': kind.toJson(),
      'status': status.toJson(),
      'options': options.toJson(valueToJson: (v) => v.toJson()),
      'createdAt': createdAt.toJson(),
      if (startedAt != null) 'startedAt': startedAt?.toJson(),
      if (closedAt != null) 'closedAt': closedAt?.toJson(),
      if (revealedAt != null) 'revealedAt': revealedAt?.toJson(),
      'eligibleCount': eligibleCount,
      'queuePosition': queuePosition,
      if (timer != null) 'timer': timer?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PollInfo',
      'pollId': pollId,
      'question': question,
      'kind': kind.toJson(),
      'status': status.toJson(),
      'options': options.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'createdAt': createdAt.toJson(),
      if (startedAt != null) 'startedAt': startedAt?.toJson(),
      if (closedAt != null) 'closedAt': closedAt?.toJson(),
      if (revealedAt != null) 'revealedAt': revealedAt?.toJson(),
      'eligibleCount': eligibleCount,
      'queuePosition': queuePosition,
      if (timer != null) 'timer': timer?.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _UndefinedPollInfo$timer extends _isc.UndefinedSentinel
    implements _i3gzh4dq.PollTimerInfo {
  const _UndefinedPollInfo$timer();
}

class _PollInfoImpl extends PollInfo {
  _PollInfoImpl({
    required int pollId,
    required String question,
    _ijpvpx87.PollKind? kind,
    required _igde4y22.PollStatus status,
    required List<_id298mjc.PollOptionInfo> options,
    required DateTime createdAt,
    DateTime? startedAt,
    DateTime? closedAt,
    DateTime? revealedAt,
    required int eligibleCount,
    int? queuePosition,
    _i3gzh4dq.PollTimerInfo? timer,
  }) : super._(
         pollId: pollId,
         question: question,
         kind: kind,
         status: status,
         options: options,
         createdAt: createdAt,
         startedAt: startedAt,
         closedAt: closedAt,
         revealedAt: revealedAt,
         eligibleCount: eligibleCount,
         queuePosition: queuePosition,
         timer: timer,
       );

  /// Returns a shallow copy of this [PollInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PollInfo copyWith({
    int? pollId,
    String? question,
    _ijpvpx87.PollKind? kind,
    _igde4y22.PollStatus? status,
    List<_id298mjc.PollOptionInfo>? options,
    DateTime? createdAt,
    DateTime? startedAt = const _isc.$UndefinedDateTime(),
    DateTime? closedAt = const _isc.$UndefinedDateTime(),
    DateTime? revealedAt = const _isc.$UndefinedDateTime(),
    int? eligibleCount,
    int? queuePosition,
    _i3gzh4dq.PollTimerInfo? timer = const _UndefinedPollInfo$timer(),
  }) {
    return PollInfo(
      pollId: pollId ?? this.pollId,
      question: question ?? this.question,
      kind: kind ?? this.kind,
      status: status ?? this.status,
      options: options ?? this.options.map((e0) => e0.copyWith()).toList(),
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt is _isc.UndefinedSentinel
          ? this.startedAt
          : startedAt,
      closedAt: closedAt is _isc.UndefinedSentinel ? this.closedAt : closedAt,
      revealedAt: revealedAt is _isc.UndefinedSentinel
          ? this.revealedAt
          : revealedAt,
      eligibleCount: eligibleCount ?? this.eligibleCount,
      queuePosition: queuePosition ?? this.queuePosition,
      timer: timer is _isc.UndefinedSentinel ? this.timer?.copyWith() : timer,
    );
  }
}
