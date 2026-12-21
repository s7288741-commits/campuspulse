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
import '../../results/models/option_result.dart' as _i24is760;
import '../../results/models/word_count.dart' as _i0aziohc;

/// Aggregated results of one poll, computed from the votes in PostgreSQL.
abstract class PollResults
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PollResults._({
    required this.pollId,
    required this.totalVotes,
    required this.options,
    this.average,
    this.words,
  });

  factory PollResults({
    required int pollId,
    required int totalVotes,
    required List<_i24is760.OptionResult> options,
    double? average,
    List<_i0aziohc.WordCount>? words,
  }) = _PollResultsImpl;

  factory PollResults.fromJson(Map<String, dynamic> jsonSerialization) {
    return PollResults(
      pollId: jsonSerialization['pollId'] as int,
      totalVotes: jsonSerialization['totalVotes'] as int,
      options: _ios9a6x4.Protocol().deserialize<List<_i24is760.OptionResult>>(
        jsonSerialization['options'],
      ),
      average: (jsonSerialization['average'] as num?)?.toDouble(),
      words: jsonSerialization['words'] == null
          ? null
          : _ios9a6x4.Protocol().deserialize<List<_i0aziohc.WordCount>>(
              jsonSerialization['words'],
            ),
    );
  }

  int pollId;

  /// Number of people who answered. For choice, rating and quiz polls it
  /// equals the sum of the option votes; in a multiChoice poll one person
  /// can count for several options.
  int totalVotes;

  /// In display order. Empty for a wordCloud poll.
  List<_i24is760.OptionResult> options;

  /// rating only: mean of the answers, null while nobody has answered.
  double? average;

  /// wordCloud only: the most given answers (at most 50), most first,
  /// then alphabetical.
  List<_i0aziohc.WordCount>? words;

  /// Returns a shallow copy of this [PollResults]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PollResults copyWith({
    int? pollId,
    int? totalVotes,
    List<_i24is760.OptionResult>? options,
    double? average,
    List<_i0aziohc.WordCount>? words =
        const _isc.$UndefinedList<_i0aziohc.WordCount>(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PollResults',
      'pollId': pollId,
      'totalVotes': totalVotes,
      'options': options.toJson(valueToJson: (v) => v.toJson()),
      if (average != null) 'average': average,
      if (words != null) 'words': words?.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PollResults',
      'pollId': pollId,
      'totalVotes': totalVotes,
      'options': options.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (average != null) 'average': average,
      if (words != null)
        'words': words?.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PollResultsImpl extends PollResults {
  _PollResultsImpl({
    required int pollId,
    required int totalVotes,
    required List<_i24is760.OptionResult> options,
    double? average,
    List<_i0aziohc.WordCount>? words,
  }) : super._(
         pollId: pollId,
         totalVotes: totalVotes,
         options: options,
         average: average,
         words: words,
       );

  /// Returns a shallow copy of this [PollResults]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PollResults copyWith({
    int? pollId,
    int? totalVotes,
    List<_i24is760.OptionResult>? options,
    Object? average = _Undefined,
    List<_i0aziohc.WordCount>? words =
        const _isc.$UndefinedList<_i0aziohc.WordCount>(),
  }) {
    return PollResults(
      pollId: pollId ?? this.pollId,
      totalVotes: totalVotes ?? this.totalVotes,
      options: options ?? this.options.map((e0) => e0.copyWith()).toList(),
      average: average is double? ? average : this.average,
      words: words is _isc.UndefinedSentinel
          ? this.words?.map((e0) => e0.copyWith()).toList()
          : words,
    );
  }
}
