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
import '../../common/models/campuspulse_error_code.dart' as _ikm6cisp;

/// The single error type every CampusPulse endpoint throws on purpose.
/// It is serialized to the client, so the Flutter app can catch it as
/// `on CampusPulseException catch (e)` and switch on `e.code`.
/// Unexpected failures (e.g. database outages) are NOT converted to this
/// type: the client receives a generic server error without internals.
abstract class CampusPulseException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  CampusPulseException._({
    required this.code,
    required this.message,
  });

  factory CampusPulseException({
    required _ikm6cisp.CampusPulseErrorCode code,
    required String message,
  }) = _CampusPulseExceptionImpl;

  factory CampusPulseException.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return CampusPulseException(
      code: _ikm6cisp.CampusPulseErrorCode.fromJson(
        (jsonSerialization['code'] as String),
      ),
      message: jsonSerialization['message'] as String,
    );
  }

  _ikm6cisp.CampusPulseErrorCode code;

  String message;

  /// Returns a shallow copy of this [CampusPulseException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CampusPulseException copyWith({
    _ikm6cisp.CampusPulseErrorCode? code,
    String? message,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CampusPulseException',
      'code': code.toJson(),
      'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CampusPulseException',
      'code': code.toJson(),
      'message': message,
    };
  }

  @override
  String toString() {
    return 'CampusPulseException(code: $code, message: $message)';
  }
}

class _CampusPulseExceptionImpl extends CampusPulseException {
  _CampusPulseExceptionImpl({
    required _ikm6cisp.CampusPulseErrorCode code,
    required String message,
  }) : super._(
         code: code,
         message: message,
       );

  /// Returns a shallow copy of this [CampusPulseException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CampusPulseException copyWith({
    _ikm6cisp.CampusPulseErrorCode? code,
    String? message,
  }) {
    return CampusPulseException(
      code: code ?? this.code,
      message: message ?? this.message,
    );
  }
}
