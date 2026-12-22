import '../utils/plural.dart';

/// Pure form validators. Return an error message, or null when valid.
abstract final class Validators {
  static final _codePattern = RegExp(r'^[A-Z0-9]{6}$');

  /// Control characters, zero-width and bidirectional-override characters.
  /// They can hide text or reorder it on screen, so they are rejected.
  static final _unsafe = RegExp(
    r'[\u0000-\u001F\u007F-\u009F\u200B-\u200F\u202A-\u202E\u2060-\u2069\uFEFF]',
  );

  static const _unsafeMessage = 'Please remove hidden or control characters.';

  static bool hasUnsafeChars(String v) => _unsafe.hasMatch(v);

  /// Trims and collapses runs of whitespace. Used before storing text.
  static String normalize(String v) => v.trim().replaceAll(RegExp(r'\s+'), ' ');

  static String? roomName(String? v) {
    final t = (v ?? '').trim();
    if (hasUnsafeChars(t)) return _unsafeMessage;
    if (t.isEmpty) return 'Give your room a name.';
    if (t.length < 3) return 'Room names need at least 3 characters.';
    if (t.length > 60) return 'Keep the name under 60 characters.';
    return null;
  }

  /// Optional. Empty is fine.
  static String? roomDescription(String? v) {
    final t = (v ?? '').trim();
    if (hasUnsafeChars(t.replaceAll(RegExp(r'[\n\t]'), ' '))) {
      return _unsafeMessage;
    }
    if (t.length > 140) return 'Keep the description under 140 characters.';
    return null;
  }

  static String? roomCode(String? v) {
    final t = (v ?? '').trim().toUpperCase();
    if (t.isEmpty) return 'Enter the 6-character room code.';
    if (!_codePattern.hasMatch(t)) {
      return 'Room codes are 6 letters or numbers.';
    }
    return null;
  }

  static String? nickname(String? v) {
    final t = (v ?? '').trim();
    if (hasUnsafeChars(t)) return _unsafeMessage;
    if (t.isEmpty) return 'Pick a nickname so others can see you.';
    if (t.length < 2) return 'Nicknames need at least 2 characters.';
    if (t.length > 20) return 'Keep it under 20 characters.';
    return null;
  }

  static const wordMaxLength = 30;
  static final _edgePunctuation = RegExp(
    r'^[\s.,;:!?"\x27()\[\]{}\u2018\u2019\u201C\u201D-]+|'
    r'[\s.,;:!?"\x27()\[\]{}\u2018\u2019\u201C\u201D-]+$',
  );

  /// Word-cloud answer, checked the way the server checks it: a word or
  /// phrase of at most 3 words and 30 characters.
  static String? wordAnswer(String? v) {
    final t = normalize(v ?? '').replaceAll(_edgePunctuation, '');
    if (hasUnsafeChars(t)) return _unsafeMessage;
    if (t.isEmpty) return 'Type a word or a short phrase first.';
    if (t.length > wordMaxLength || t.split(' ').length > 3) {
      return 'Keep it short: at most 3 words and $wordMaxLength characters.';
    }
    return null;
  }

  static String? pollQuestion(String? v) {
    final t = (v ?? '').trim();
    if (hasUnsafeChars(t)) return _unsafeMessage;
    if (t.isEmpty) return 'Write the question participants will answer.';
    if (t.length < 5) return 'Make the question a little longer.';
    if (t.length > 200) return 'Keep the question under 200 characters.';
    return null;
  }

  /// Per-option errors keyed by index: empty options and case-insensitive
  /// duplicates (the later occurrence is flagged). Also enforces a minimum
  /// of two options via [optionCount].
  static Map<int, String> pollOptionErrors(List<String> options) {
    final errors = <int, String>{};
    final seen = <String>{};
    for (var i = 0; i < options.length; i++) {
      final t = options[i].trim();
      if (t.isEmpty) {
        errors[i] = 'Add an answer or remove this option.';
        continue;
      }
      if (hasUnsafeChars(t)) {
        errors[i] = _unsafeMessage;
        continue;
      }
      if (t.length > 80) {
        errors[i] = 'Keep answers under 80 characters.';
        continue;
      }
      if (!seen.add(normalize(t).toLowerCase())) {
        errors[i] = 'This answer is already listed.';
      }
    }
    return errors;
  }

  /// Audience question: plain text, 8 to 200 characters.
  static String? question(String? v) {
    final t = (v ?? '').trim();
    if (hasUnsafeChars(t)) return _unsafeMessage;
    if (t.isEmpty) return 'Write your question first.';
    if (t.length < 8) {
      return 'Add a little more detail (at least 8 characters).';
    }
    if (t.length > 200) return 'Keep the question under 200 characters.';
    return null;
  }

  static const minPollSeconds = 10;
  static const maxPollSeconds = 3600;

  /// Poll duration in seconds; null means "no timer" and is valid.
  static String? pollDuration(int? seconds) {
    if (seconds == null) return null;
    if (seconds < minPollSeconds) {
      return 'Use at least ${plural(minPollSeconds, 'second')}.';
    }
    if (seconds > maxPollSeconds) return 'Use at most 60 minutes.';
    return null;
  }

  static String? optionCount(int count, {int min = 2, int max = 6}) {
    if (count < min) return 'A poll needs at least $min options.';
    if (count > max) return 'Polls can have up to $max options.';
    return null;
  }
}
