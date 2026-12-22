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
import '../../report/models/poll_analytics.dart' as _ialpb2cz;

/// Session analytics for the host, computed from stored rows only.
abstract class RoomAnalytics
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RoomAnalytics._({
    required this.roomId,
    required this.joined,
    required this.removed,
    required this.answeredAtLeastOne,
    required this.polls,
    required this.totalAnswers,
    required this.answersPerPerson,
  });

  factory RoomAnalytics({
    required int roomId,
    required int joined,
    required int removed,
    required int answeredAtLeastOne,
    required List<_ialpb2cz.PollAnalytics> polls,
    required int totalAnswers,
    required List<int> answersPerPerson,
  }) = _RoomAnalyticsImpl;

  factory RoomAnalytics.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoomAnalytics(
      roomId: jsonSerialization['roomId'] as int,
      joined: jsonSerialization['joined'] as int,
      removed: jsonSerialization['removed'] as int,
      answeredAtLeastOne: jsonSerialization['answeredAtLeastOne'] as int,
      polls: _ios9a6x4.Protocol().deserialize<List<_ialpb2cz.PollAnalytics>>(
        jsonSerialization['polls'],
      ),
      totalAnswers: jsonSerialization['totalAnswers'] as int,
      answersPerPerson: _ios9a6x4.Protocol().deserialize<List<int>>(
        jsonSerialization['answersPerPerson'],
      ),
    );
  }

  int roomId;

  /// Everyone who joined, including people the host removed.
  int joined;

  /// People the host removed (their earlier answers still count).
  int removed;

  /// People who answered at least one poll.
  int answeredAtLeastOne;

  /// Polls that were started (drafts are not counted).
  List<_ialpb2cz.PollAnalytics> polls;

  /// Answers across all started polls (one per person per poll).
  int totalAnswers;

  /// Index n = number of people who answered exactly n of the started polls.
  List<int> answersPerPerson;

  /// Returns a shallow copy of this [RoomAnalytics]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RoomAnalytics copyWith({
    int? roomId,
    int? joined,
    int? removed,
    int? answeredAtLeastOne,
    List<_ialpb2cz.PollAnalytics>? polls,
    int? totalAnswers,
    List<int>? answersPerPerson,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoomAnalytics',
      'roomId': roomId,
      'joined': joined,
      'removed': removed,
      'answeredAtLeastOne': answeredAtLeastOne,
      'polls': polls.toJson(valueToJson: (v) => v.toJson()),
      'totalAnswers': totalAnswers,
      'answersPerPerson': answersPerPerson.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoomAnalytics',
      'roomId': roomId,
      'joined': joined,
      'removed': removed,
      'answeredAtLeastOne': answeredAtLeastOne,
      'polls': polls.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'totalAnswers': totalAnswers,
      'answersPerPerson': answersPerPerson.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _RoomAnalyticsImpl extends RoomAnalytics {
  _RoomAnalyticsImpl({
    required int roomId,
    required int joined,
    required int removed,
    required int answeredAtLeastOne,
    required List<_ialpb2cz.PollAnalytics> polls,
    required int totalAnswers,
    required List<int> answersPerPerson,
  }) : super._(
         roomId: roomId,
         joined: joined,
         removed: removed,
         answeredAtLeastOne: answeredAtLeastOne,
         polls: polls,
         totalAnswers: totalAnswers,
         answersPerPerson: answersPerPerson,
       );

  /// Returns a shallow copy of this [RoomAnalytics]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RoomAnalytics copyWith({
    int? roomId,
    int? joined,
    int? removed,
    int? answeredAtLeastOne,
    List<_ialpb2cz.PollAnalytics>? polls,
    int? totalAnswers,
    List<int>? answersPerPerson,
  }) {
    return RoomAnalytics(
      roomId: roomId ?? this.roomId,
      joined: joined ?? this.joined,
      removed: removed ?? this.removed,
      answeredAtLeastOne: answeredAtLeastOne ?? this.answeredAtLeastOne,
      polls: polls ?? this.polls.map((e0) => e0.copyWith()).toList(),
      totalAnswers: totalAnswers ?? this.totalAnswers,
      answersPerPerson:
          answersPerPerson ?? this.answersPerPerson.map((e0) => e0).toList(),
    );
  }
}
