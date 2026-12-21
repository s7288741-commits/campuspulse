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

/// Confirmation of a saved vote. Contains only the total number of votes,
/// not per-option counts (those stay hidden until the host reveals).
abstract class VoteReceipt
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  VoteReceipt._({
    required this.pollId,
    this.optionId,
    required this.totalVotes,
    required this.votedAt,
  });

  factory VoteReceipt({
    required int pollId,
    int? optionId,
    required int totalVotes,
    required DateTime votedAt,
  }) = _VoteReceiptImpl;

  factory VoteReceipt.fromJson(Map<String, dynamic> jsonSerialization) {
    return VoteReceipt(
      pollId: jsonSerialization['pollId'] as int,
      optionId: jsonSerialization['optionId'] as int?,
      totalVotes: jsonSerialization['totalVotes'] as int,
      votedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['votedAt'],
      ),
    );
  }

  int pollId;

  /// The option picked (choice, rating, quiz); null otherwise.
  int? optionId;

  int totalVotes;

  DateTime votedAt;

  /// Returns a shallow copy of this [VoteReceipt]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  VoteReceipt copyWith({
    int? pollId,
    int? optionId,
    int? totalVotes,
    DateTime? votedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VoteReceipt',
      'pollId': pollId,
      if (optionId != null) 'optionId': optionId,
      'totalVotes': totalVotes,
      'votedAt': votedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VoteReceipt',
      'pollId': pollId,
      if (optionId != null) 'optionId': optionId,
      'totalVotes': totalVotes,
      'votedAt': votedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _VoteReceiptImpl extends VoteReceipt {
  _VoteReceiptImpl({
    required int pollId,
    int? optionId,
    required int totalVotes,
    required DateTime votedAt,
  }) : super._(
         pollId: pollId,
         optionId: optionId,
         totalVotes: totalVotes,
         votedAt: votedAt,
       );

  /// Returns a shallow copy of this [VoteReceipt]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  VoteReceipt copyWith({
    int? pollId,
    Object? optionId = _Undefined,
    int? totalVotes,
    DateTime? votedAt,
  }) {
    return VoteReceipt(
      pollId: pollId ?? this.pollId,
      optionId: optionId is int? ? optionId : this.optionId,
      totalVotes: totalVotes ?? this.totalVotes,
      votedAt: votedAt ?? this.votedAt,
    );
  }
}
