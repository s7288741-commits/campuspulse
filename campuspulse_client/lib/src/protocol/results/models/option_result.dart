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

/// Votes for one option.
abstract class OptionResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  OptionResult._({
    required this.optionId,
    required this.optionText,
    required this.displayOrder,
    required this.votes,
    required this.percentage,
  });

  factory OptionResult({
    required int optionId,
    required String optionText,
    required int displayOrder,
    required int votes,
    required double percentage,
  }) = _OptionResultImpl;

  factory OptionResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return OptionResult(
      optionId: jsonSerialization['optionId'] as int,
      optionText: jsonSerialization['optionText'] as String,
      displayOrder: jsonSerialization['displayOrder'] as int,
      votes: jsonSerialization['votes'] as int,
      percentage: (jsonSerialization['percentage'] as num).toDouble(),
    );
  }

  int optionId;

  String optionText;

  int displayOrder;

  int votes;

  /// Percent with one decimal (e.g. 33.4). Share of all votes: the values
  /// of a poll add up to exactly 100.0 (or are all 0 with no votes). In a
  /// multiChoice poll: share of the people who answered, so the values can
  /// add up to more than 100.
  double percentage;

  /// Returns a shallow copy of this [OptionResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  OptionResult copyWith({
    int? optionId,
    String? optionText,
    int? displayOrder,
    int? votes,
    double? percentage,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OptionResult',
      'optionId': optionId,
      'optionText': optionText,
      'displayOrder': displayOrder,
      'votes': votes,
      'percentage': percentage,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OptionResult',
      'optionId': optionId,
      'optionText': optionText,
      'displayOrder': displayOrder,
      'votes': votes,
      'percentage': percentage,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _OptionResultImpl extends OptionResult {
  _OptionResultImpl({
    required int optionId,
    required String optionText,
    required int displayOrder,
    required int votes,
    required double percentage,
  }) : super._(
         optionId: optionId,
         optionText: optionText,
         displayOrder: displayOrder,
         votes: votes,
         percentage: percentage,
       );

  /// Returns a shallow copy of this [OptionResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  OptionResult copyWith({
    int? optionId,
    String? optionText,
    int? displayOrder,
    int? votes,
    double? percentage,
  }) {
    return OptionResult(
      optionId: optionId ?? this.optionId,
      optionText: optionText ?? this.optionText,
      displayOrder: displayOrder ?? this.displayOrder,
      votes: votes ?? this.votes,
      percentage: percentage ?? this.percentage,
    );
  }
}
