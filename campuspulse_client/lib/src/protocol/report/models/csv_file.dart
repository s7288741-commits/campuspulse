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

/// A CSV file built by the server (RFC 4180, CRLF line ends, UTF-8).
abstract class CsvFile
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CsvFile._({
    required this.fileName,
    required this.content,
    required this.rows,
  });

  factory CsvFile({
    required String fileName,
    required String content,
    required int rows,
  }) = _CsvFileImpl;

  factory CsvFile.fromJson(Map<String, dynamic> jsonSerialization) {
    return CsvFile(
      fileName: jsonSerialization['fileName'] as String,
      content: jsonSerialization['content'] as String,
      rows: jsonSerialization['rows'] as int,
    );
  }

  String fileName;

  String content;

  /// Data rows, not counting the header.
  int rows;

  /// Returns a shallow copy of this [CsvFile]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CsvFile copyWith({
    String? fileName,
    String? content,
    int? rows,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CsvFile',
      'fileName': fileName,
      'content': content,
      'rows': rows,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CsvFile',
      'fileName': fileName,
      'content': content,
      'rows': rows,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CsvFileImpl extends CsvFile {
  _CsvFileImpl({
    required String fileName,
    required String content,
    required int rows,
  }) : super._(
         fileName: fileName,
         content: content,
         rows: rows,
       );

  /// Returns a shallow copy of this [CsvFile]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CsvFile copyWith({
    String? fileName,
    String? content,
    int? rows,
  }) {
    return CsvFile(
      fileName: fileName ?? this.fileName,
      content: content ?? this.content,
      rows: rows ?? this.rows,
    );
  }
}
