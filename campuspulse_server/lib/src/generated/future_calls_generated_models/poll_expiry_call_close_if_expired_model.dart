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
import 'package:serverpod/serverpod.dart' as _is;

abstract class PollExpiryCallCloseIfExpiredModel
    implements _is.SerializableModel, _is.ProtocolSerialization {
  PollExpiryCallCloseIfExpiredModel._({required this.pollId});

  factory PollExpiryCallCloseIfExpiredModel({required int pollId}) =
      _PollExpiryCallCloseIfExpiredModelImpl;

  factory PollExpiryCallCloseIfExpiredModel.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return PollExpiryCallCloseIfExpiredModel(
      pollId: jsonSerialization['pollId'] as int,
    );
  }

  int pollId;

  /// Returns a shallow copy of this [PollExpiryCallCloseIfExpiredModel]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  PollExpiryCallCloseIfExpiredModel copyWith({int? pollId});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PollExpiryCallCloseIfExpiredModel',
      'pollId': pollId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _PollExpiryCallCloseIfExpiredModelImpl
    extends PollExpiryCallCloseIfExpiredModel {
  _PollExpiryCallCloseIfExpiredModelImpl({required int pollId})
    : super._(pollId: pollId);

  /// Returns a shallow copy of this [PollExpiryCallCloseIfExpiredModel]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  PollExpiryCallCloseIfExpiredModel copyWith({int? pollId}) {
    return PollExpiryCallCloseIfExpiredModel(pollId: pollId ?? this.pollId);
  }
}
