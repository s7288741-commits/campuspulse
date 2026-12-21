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

/// Public view of a poll option.
abstract class PollOptionInfo
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PollOptionInfo._({
    required this.optionId,
    required this.optionText,
    required this.displayOrder,
    this.isCorrect,
  });

  factory PollOptionInfo({
    required int optionId,
    required String optionText,
    required int displayOrder,
    bool? isCorrect,
  }) = _PollOptionInfoImpl;

  factory PollOptionInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return PollOptionInfo(
      optionId: jsonSerialization['optionId'] as int,
      optionText: jsonSerialization['optionText'] as String,
      displayOrder: jsonSerialization['displayOrder'] as int,
      isCorrect: jsonSerialization['isCorrect'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isCorrect']),
    );
  }

  int optionId;

  String optionText;

  int displayOrder;

  /// Quiz only, and only once the poll is revealed: true for the right
  /// answer. Null otherwise, so the answer cannot leak before the reveal.
  bool? isCorrect;

  /// Returns a shallow copy of this [PollOptionInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PollOptionInfo copyWith({
    int? optionId,
    String? optionText,
    int? displayOrder,
    bool? isCorrect,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PollOptionInfo',
      'optionId': optionId,
      'optionText': optionText,
      'displayOrder': displayOrder,
      if (isCorrect != null) 'isCorrect': isCorrect,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PollOptionInfo',
      'optionId': optionId,
      'optionText': optionText,
      'displayOrder': displayOrder,
      if (isCorrect != null) 'isCorrect': isCorrect,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PollOptionInfoImpl extends PollOptionInfo {
  _PollOptionInfoImpl({
    required int optionId,
    required String optionText,
    required int displayOrder,
    bool? isCorrect,
  }) : super._(
         optionId: optionId,
         optionText: optionText,
         displayOrder: displayOrder,
         isCorrect: isCorrect,
       );

  /// Returns a shallow copy of this [PollOptionInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PollOptionInfo copyWith({
    int? optionId,
    String? optionText,
    int? displayOrder,
    Object? isCorrect = _Undefined,
  }) {
    return PollOptionInfo(
      optionId: optionId ?? this.optionId,
      optionText: optionText ?? this.optionText,
      displayOrder: displayOrder ?? this.displayOrder,
      isCorrect: isCorrect is bool? ? isCorrect : this.isCorrect,
    );
  }
}
