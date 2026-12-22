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
import '../../polls/models/poll_kind.dart' as _ijpvpx87;
import '../../polls/models/poll_status.dart' as _igde4y22;

/// One started poll in [RoomAnalytics].
abstract class PollAnalytics
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PollAnalytics._({
    required this.pollId,
    required this.number,
    required this.question,
    required this.kind,
    required this.status,
    required this.eligible,
    required this.answered,
    this.startedAt,
  });

  factory PollAnalytics({
    required int pollId,
    required int number,
    required String question,
    required _ijpvpx87.PollKind kind,
    required _igde4y22.PollStatus status,
    required int eligible,
    required int answered,
    DateTime? startedAt,
  }) = _PollAnalyticsImpl;

  factory PollAnalytics.fromJson(Map<String, dynamic> jsonSerialization) {
    return PollAnalytics(
      pollId: jsonSerialization['pollId'] as int,
      number: jsonSerialization['number'] as int,
      question: jsonSerialization['question'] as String,
      kind: _ijpvpx87.PollKind.fromJson((jsonSerialization['kind'] as String)),
      status: _igde4y22.PollStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      eligible: jsonSerialization['eligible'] as int,
      answered: jsonSerialization['answered'] as int,
      startedAt: jsonSerialization['startedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['startedAt']),
    );
  }

  int pollId;

  /// 1-based, in the order the polls were started.
  int number;

  String question;

  _ijpvpx87.PollKind kind;

  _igde4y22.PollStatus status;

  /// People in the room when the poll started.
  int eligible;

  /// People who answered.
  int answered;

  DateTime? startedAt;

  /// Returns a shallow copy of this [PollAnalytics]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PollAnalytics copyWith({
    int? pollId,
    int? number,
    String? question,
    _ijpvpx87.PollKind? kind,
    _igde4y22.PollStatus? status,
    int? eligible,
    int? answered,
    DateTime? startedAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PollAnalytics',
      'pollId': pollId,
      'number': number,
      'question': question,
      'kind': kind.toJson(),
      'status': status.toJson(),
      'eligible': eligible,
      'answered': answered,
      if (startedAt != null) 'startedAt': startedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PollAnalytics',
      'pollId': pollId,
      'number': number,
      'question': question,
      'kind': kind.toJson(),
      'status': status.toJson(),
      'eligible': eligible,
      'answered': answered,
      if (startedAt != null) 'startedAt': startedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PollAnalyticsImpl extends PollAnalytics {
  _PollAnalyticsImpl({
    required int pollId,
    required int number,
    required String question,
    required _ijpvpx87.PollKind kind,
    required _igde4y22.PollStatus status,
    required int eligible,
    required int answered,
    DateTime? startedAt,
  }) : super._(
         pollId: pollId,
         number: number,
         question: question,
         kind: kind,
         status: status,
         eligible: eligible,
         answered: answered,
         startedAt: startedAt,
       );

  /// Returns a shallow copy of this [PollAnalytics]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PollAnalytics copyWith({
    int? pollId,
    int? number,
    String? question,
    _ijpvpx87.PollKind? kind,
    _igde4y22.PollStatus? status,
    int? eligible,
    int? answered,
    DateTime? startedAt = const _isc.$UndefinedDateTime(),
  }) {
    return PollAnalytics(
      pollId: pollId ?? this.pollId,
      number: number ?? this.number,
      question: question ?? this.question,
      kind: kind ?? this.kind,
      status: status ?? this.status,
      eligible: eligible ?? this.eligible,
      answered: answered ?? this.answered,
      startedAt: startedAt is _isc.UndefinedSentinel
          ? this.startedAt
          : startedAt,
    );
  }
}
