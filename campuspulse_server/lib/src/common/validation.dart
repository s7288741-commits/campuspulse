import '../generated/protocol.dart';
import '../rooms/room_codes.dart';
import 'errors.dart';
import 'tokens.dart';

/// Server-side input validation. The Flutter app may validate too, for a
/// better user experience, but these checks are the ones that count.
abstract final class Validate {
  static const roomNameMaxLength = 60;
  static const nicknameMaxLength = 24;
  static const questionMaxLength = 200;
  static const optionMaxLength = 80;
  static const minOptions = 2;
  static const maxOptions = 6;

  static final RegExp _whitespace = RegExp(r'\s+');

  /// Control characters, zero-width characters and text-direction
  /// overrides. They can hide text or make it display reversed (a nickname
  /// that looks like someone else's), so they are refused everywhere.
  static final RegExp _unsafeChars = RegExp(
    r'[\u0000-\u001F\u007F-\u009F\u200B-\u200F\u202A-\u202E\u2060-\u2069\uFEFF]',
  );

  /// Trims and collapses whitespace; 1-60 characters.
  static String roomName(String raw) =>
      _text(raw, field: 'Room name', maxLength: roomNameMaxLength);

  /// Trims and collapses whitespace; 1-24 characters.
  static String nickname(String raw) =>
      _text(raw, field: 'Nickname', maxLength: nicknameMaxLength);

  /// Trims and collapses whitespace; 1-200 characters.
  static String question(String raw) =>
      _text(raw, field: 'Question', maxLength: questionMaxLength);

  /// Optional room description: null or blank means none; else up to 140
  /// characters after trimming and collapsing whitespace.
  static String? roomDescription(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    return _text(raw, field: 'Description', maxLength: 140);
  }

  /// Audience question: trims and collapses whitespace; 8-200 characters.
  static String questionText(String raw) {
    final value = _text(raw, field: 'Question', maxLength: 200);
    if (value.runes.length < 8) {
      throw cpError(
        CampusPulseErrorCode.invalidInput,
        'Question must be at least 8 characters.',
      );
    }
    return value;
  }

  /// 2-6 options, each 1-80 characters after trimming, no duplicates
  /// (ignoring case). Order is preserved.
  static List<String> options(List<String> raw) {
    if (raw.length < minOptions || raw.length > maxOptions) {
      throw cpError(
        CampusPulseErrorCode.invalidInput,
        'A poll needs between $minOptions and $maxOptions options.',
      );
    }
    final cleaned = <String>[];
    final seen = <String>{};
    for (var i = 0; i < raw.length; i++) {
      final option = _text(
        raw[i],
        field: 'Option ${i + 1}',
        maxLength: optionMaxLength,
      );
      if (!seen.add(option.toLowerCase())) {
        throw cpError(
          CampusPulseErrorCode.invalidInput,
          'Options must be different from each other ("$option" repeats).',
        );
      }
      cleaned.add(option);
    }
    return cleaned;
  }

  static const wordMaxLength = 30;
  static const wordMaxWords = 3;
  static final RegExp _edgePunctuation = RegExp(
    r'^[\s.,;:!?"\x27()\[\]{}\u2018\u2019\u201C\u201D-]+|'
    r'[\s.,;:!?"\x27()\[\]{}\u2018\u2019\u201C\u201D-]+$',
  );

  /// Word-cloud answer, normalised so the same answer is counted once:
  /// lower case, single spaces, no punctuation at either end
  /// ("  Pizza! " -> "pizza"). 1-30 characters and at most 3 words.
  static String word(String raw) {
    final value = _text(
      raw,
      field: 'Answer',
      maxLength: 200,
    ).replaceAll(_edgePunctuation, '').toLowerCase();
    if (value.isEmpty) {
      throw cpError(
        CampusPulseErrorCode.invalidInput,
        'Answer must contain a word.',
      );
    }
    if (value.runes.length > wordMaxLength ||
        value.split(' ').length > wordMaxWords) {
      throw cpError(
        CampusPulseErrorCode.invalidInput,
        'Keep it short: at most $wordMaxWords words and $wordMaxLength '
        'characters.',
      );
    }
    return value;
  }

  /// Accepts lower case and surrounding spaces ("k7qm2x " -> "K7QM2X").
  static String roomCode(String raw) {
    final code = raw.trim().toUpperCase();
    if (!RoomCodes.isValidFormat(code)) {
      throw cpError(
        CampusPulseErrorCode.invalidInput,
        'Room code must be ${RoomCodes.length} letters or digits.',
      );
    }
    return code;
  }

  /// A missing or oversized token is simply not a valid credential.
  static String token(String raw) {
    if (raw.isEmpty || raw.length > Tokens.maxLength) {
      throw cpError(
        CampusPulseErrorCode.unauthorized,
        'Missing or invalid credential.',
      );
    }
    return raw;
  }

  static String _text(
    String raw, {
    required String field,
    required int maxLength,
  }) {
    final value = raw.trim().replaceAll(_whitespace, ' ');
    if (value.isEmpty) {
      throw cpError(
        CampusPulseErrorCode.invalidInput,
        '$field must not be empty.',
      );
    }
    if (value.runes.length > maxLength) {
      throw cpError(
        CampusPulseErrorCode.invalidInput,
        '$field must be at most $maxLength characters.',
      );
    }
    if (_unsafeChars.hasMatch(value)) {
      throw cpError(
        CampusPulseErrorCode.invalidInput,
        '$field contains invalid characters.',
      );
    }
    return value;
  }
}
