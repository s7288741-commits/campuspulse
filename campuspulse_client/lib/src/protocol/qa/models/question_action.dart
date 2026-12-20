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

/// Host moderation actions.
///   approve: pending, rejected or hidden -> approved
///   reject:  pending -> rejected
///   answer:  approved -> answered
///   hideQuestion: approved or answered -> hidden (also unpins)
///   (named so because `hide` is a reserved word in Dart)
///   pin / unpin: public questions only; at most 3 pinned per room
enum QuestionAction implements _isc.SerializableModel {
  approve,
  reject,
  answer,
  hideQuestion,
  pin,
  unpin;

  static QuestionAction fromJson(String name) {
    switch (name) {
      case 'approve':
        return QuestionAction.approve;
      case 'reject':
        return QuestionAction.reject;
      case 'answer':
        return QuestionAction.answer;
      case 'hideQuestion':
        return QuestionAction.hideQuestion;
      case 'pin':
        return QuestionAction.pin;
      case 'unpin':
        return QuestionAction.unpin;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "QuestionAction"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
