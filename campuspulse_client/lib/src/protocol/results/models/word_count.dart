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

/// How many people gave one word-cloud answer.
abstract class WordCount
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  WordCount._({
    required this.word,
    required this.count,
  });

  factory WordCount({
    required String word,
    required int count,
  }) = _WordCountImpl;

  factory WordCount.fromJson(Map<String, dynamic> jsonSerialization) {
    return WordCount(
      word: jsonSerialization['word'] as String,
      count: jsonSerialization['count'] as int,
    );
  }

  String word;

  int count;

  /// Returns a shallow copy of this [WordCount]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  WordCount copyWith({
    String? word,
    int? count,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WordCount',
      'word': word,
      'count': count,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WordCount',
      'word': word,
      'count': count,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _WordCountImpl extends WordCount {
  _WordCountImpl({
    required String word,
    required int count,
  }) : super._(
         word: word,
         count: count,
       );

  /// Returns a shallow copy of this [WordCount]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  WordCount copyWith({
    String? word,
    int? count,
  }) {
    return WordCount(
      word: word ?? this.word,
      count: count ?? this.count,
    );
  }
}
