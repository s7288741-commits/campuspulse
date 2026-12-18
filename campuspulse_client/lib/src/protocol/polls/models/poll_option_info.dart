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
  });

  factory PollOptionInfo({
    required int optionId,
    required String optionText,
    required int displayOrder,
  }) = _PollOptionInfoImpl;

  factory PollOptionInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return PollOptionInfo(
      optionId: jsonSerialization['optionId'] as int,
      optionText: jsonSerialization['optionText'] as String,
      displayOrder: jsonSerialization['displayOrder'] as int,
    );
  }

  int optionId;

  String optionText;

  int displayOrder;

  /// Returns a shallow copy of this [PollOptionInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PollOptionInfo copyWith({
    int? optionId,
    String? optionText,
    int? displayOrder,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PollOptionInfo',
      'optionId': optionId,
      'optionText': optionText,
      'displayOrder': displayOrder,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PollOptionInfo',
      'optionId': optionId,
      'optionText': optionText,
      'displayOrder': displayOrder,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PollOptionInfoImpl extends PollOptionInfo {
  _PollOptionInfoImpl({
    required int optionId,
    required String optionText,
    required int displayOrder,
  }) : super._(
         optionId: optionId,
         optionText: optionText,
         displayOrder: displayOrder,
       );

  /// Returns a shallow copy of this [PollOptionInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PollOptionInfo copyWith({
    int? optionId,
    String? optionText,
    int? displayOrder,
  }) {
    return PollOptionInfo(
      optionId: optionId ?? this.optionId,
      optionText: optionText ?? this.optionText,
      displayOrder: displayOrder ?? this.displayOrder,
    );
  }
}
