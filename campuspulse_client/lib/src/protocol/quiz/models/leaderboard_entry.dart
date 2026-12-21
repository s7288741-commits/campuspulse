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

/// One person on the quiz leaderboard.
abstract class LeaderboardEntry
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LeaderboardEntry._({
    required this.participantId,
    required this.nickname,
    required this.points,
    required this.answered,
    required this.rank,
  });

  factory LeaderboardEntry({
    required int participantId,
    required String nickname,
    required int points,
    required int answered,
    required int rank,
  }) = _LeaderboardEntryImpl;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return LeaderboardEntry(
      participantId: jsonSerialization['participantId'] as int,
      nickname: jsonSerialization['nickname'] as String,
      points: jsonSerialization['points'] as int,
      answered: jsonSerialization['answered'] as int,
      rank: jsonSerialization['rank'] as int,
    );
  }

  int participantId;

  String nickname;

  /// Sum of the points of revealed quiz polls (1 per right answer).
  int points;

  /// Revealed quiz polls this person answered.
  int answered;

  /// Competition ranking: equal points share a rank (1, 1, 3).
  int rank;

  /// Returns a shallow copy of this [LeaderboardEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LeaderboardEntry copyWith({
    int? participantId,
    String? nickname,
    int? points,
    int? answered,
    int? rank,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LeaderboardEntry',
      'participantId': participantId,
      'nickname': nickname,
      'points': points,
      'answered': answered,
      'rank': rank,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LeaderboardEntry',
      'participantId': participantId,
      'nickname': nickname,
      'points': points,
      'answered': answered,
      'rank': rank,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _LeaderboardEntryImpl extends LeaderboardEntry {
  _LeaderboardEntryImpl({
    required int participantId,
    required String nickname,
    required int points,
    required int answered,
    required int rank,
  }) : super._(
         participantId: participantId,
         nickname: nickname,
         points: points,
         answered: answered,
         rank: rank,
       );

  /// Returns a shallow copy of this [LeaderboardEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LeaderboardEntry copyWith({
    int? participantId,
    String? nickname,
    int? points,
    int? answered,
    int? rank,
  }) {
    return LeaderboardEntry(
      participantId: participantId ?? this.participantId,
      nickname: nickname ?? this.nickname,
      points: points ?? this.points,
      answered: answered ?? this.answered,
      rank: rank ?? this.rank,
    );
  }
}
