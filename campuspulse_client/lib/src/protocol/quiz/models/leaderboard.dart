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
import '../../quiz/models/leaderboard_entry.dart' as _ihx2s514;

/// Quiz leaderboard of a room, computed from stored points.
abstract class Leaderboard
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Leaderboard._({
    required this.roomId,
    required this.revealedQuizzes,
    required this.entries,
  });

  factory Leaderboard({
    required int roomId,
    required int revealedQuizzes,
    required List<_ihx2s514.LeaderboardEntry> entries,
  }) = _LeaderboardImpl;

  factory Leaderboard.fromJson(Map<String, dynamic> jsonSerialization) {
    return Leaderboard(
      roomId: jsonSerialization['roomId'] as int,
      revealedQuizzes: jsonSerialization['revealedQuizzes'] as int,
      entries: _ios9a6x4.Protocol()
          .deserialize<List<_ihx2s514.LeaderboardEntry>>(
            jsonSerialization['entries'],
          ),
    );
  }

  int roomId;

  /// Quiz polls revealed so far; only these count.
  int revealedQuizzes;

  /// Everyone still in the room, best first; ties by nickname.
  List<_ihx2s514.LeaderboardEntry> entries;

  /// Returns a shallow copy of this [Leaderboard]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Leaderboard copyWith({
    int? roomId,
    int? revealedQuizzes,
    List<_ihx2s514.LeaderboardEntry>? entries,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Leaderboard',
      'roomId': roomId,
      'revealedQuizzes': revealedQuizzes,
      'entries': entries.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Leaderboard',
      'roomId': roomId,
      'revealedQuizzes': revealedQuizzes,
      'entries': entries.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _LeaderboardImpl extends Leaderboard {
  _LeaderboardImpl({
    required int roomId,
    required int revealedQuizzes,
    required List<_ihx2s514.LeaderboardEntry> entries,
  }) : super._(
         roomId: roomId,
         revealedQuizzes: revealedQuizzes,
         entries: entries,
       );

  /// Returns a shallow copy of this [Leaderboard]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Leaderboard copyWith({
    int? roomId,
    int? revealedQuizzes,
    List<_ihx2s514.LeaderboardEntry>? entries,
  }) {
    return Leaderboard(
      roomId: roomId ?? this.roomId,
      revealedQuizzes: revealedQuizzes ?? this.revealedQuizzes,
      entries: entries ?? this.entries.map((e0) => e0.copyWith()).toList(),
    );
  }
}
