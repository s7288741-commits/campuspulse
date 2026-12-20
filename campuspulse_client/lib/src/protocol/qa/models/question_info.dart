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
import '../../qa/models/question_status.dart' as _iyfevyqq;

/// Public view of a question. Never says who upvoted.
abstract class QuestionInfo
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  QuestionInfo._({
    required this.questionId,
    required this.authorParticipantId,
    required this.authorNickname,
    required this.text,
    required this.status,
    required this.pinned,
    required this.upvotes,
    required this.createdAt,
    this.viewerUpvoted,
  });

  factory QuestionInfo({
    required int questionId,
    required int authorParticipantId,
    required String authorNickname,
    required String text,
    required _iyfevyqq.QuestionStatus status,
    required bool pinned,
    required int upvotes,
    required DateTime createdAt,
    bool? viewerUpvoted,
  }) = _QuestionInfoImpl;

  factory QuestionInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return QuestionInfo(
      questionId: jsonSerialization['questionId'] as int,
      authorParticipantId: jsonSerialization['authorParticipantId'] as int,
      authorNickname: jsonSerialization['authorNickname'] as String,
      text: jsonSerialization['text'] as String,
      status: _iyfevyqq.QuestionStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      pinned: _isc.BoolJsonExtension.fromJson(jsonSerialization['pinned']),
      upvotes: jsonSerialization['upvotes'] as int,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      viewerUpvoted: jsonSerialization['viewerUpvoted'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['viewerUpvoted']),
    );
  }

  int questionId;

  /// Compare with RoomState.viewerParticipantId to mark "my question".
  int authorParticipantId;

  String authorNickname;

  String text;

  _iyfevyqq.QuestionStatus status;

  bool pinned;

  int upvotes;

  DateTime createdAt;

  /// Whether the caller upvoted it. Set in listQuestions and RoomState;
  /// null in stream events (they go to many people at once).
  bool? viewerUpvoted;

  /// Returns a shallow copy of this [QuestionInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  QuestionInfo copyWith({
    int? questionId,
    int? authorParticipantId,
    String? authorNickname,
    String? text,
    _iyfevyqq.QuestionStatus? status,
    bool? pinned,
    int? upvotes,
    DateTime? createdAt,
    bool? viewerUpvoted,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'QuestionInfo',
      'questionId': questionId,
      'authorParticipantId': authorParticipantId,
      'authorNickname': authorNickname,
      'text': text,
      'status': status.toJson(),
      'pinned': pinned,
      'upvotes': upvotes,
      'createdAt': createdAt.toJson(),
      if (viewerUpvoted != null) 'viewerUpvoted': viewerUpvoted,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'QuestionInfo',
      'questionId': questionId,
      'authorParticipantId': authorParticipantId,
      'authorNickname': authorNickname,
      'text': text,
      'status': status.toJson(),
      'pinned': pinned,
      'upvotes': upvotes,
      'createdAt': createdAt.toJson(),
      if (viewerUpvoted != null) 'viewerUpvoted': viewerUpvoted,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _QuestionInfoImpl extends QuestionInfo {
  _QuestionInfoImpl({
    required int questionId,
    required int authorParticipantId,
    required String authorNickname,
    required String text,
    required _iyfevyqq.QuestionStatus status,
    required bool pinned,
    required int upvotes,
    required DateTime createdAt,
    bool? viewerUpvoted,
  }) : super._(
         questionId: questionId,
         authorParticipantId: authorParticipantId,
         authorNickname: authorNickname,
         text: text,
         status: status,
         pinned: pinned,
         upvotes: upvotes,
         createdAt: createdAt,
         viewerUpvoted: viewerUpvoted,
       );

  /// Returns a shallow copy of this [QuestionInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  QuestionInfo copyWith({
    int? questionId,
    int? authorParticipantId,
    String? authorNickname,
    String? text,
    _iyfevyqq.QuestionStatus? status,
    bool? pinned,
    int? upvotes,
    DateTime? createdAt,
    Object? viewerUpvoted = _Undefined,
  }) {
    return QuestionInfo(
      questionId: questionId ?? this.questionId,
      authorParticipantId: authorParticipantId ?? this.authorParticipantId,
      authorNickname: authorNickname ?? this.authorNickname,
      text: text ?? this.text,
      status: status ?? this.status,
      pinned: pinned ?? this.pinned,
      upvotes: upvotes ?? this.upvotes,
      createdAt: createdAt ?? this.createdAt,
      viewerUpvoted: viewerUpvoted is bool?
          ? viewerUpvoted
          : this.viewerUpvoted,
    );
  }
}
