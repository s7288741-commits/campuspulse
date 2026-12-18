import '../generated/protocol.dart';
import '../rooms/room_codes.dart';
import 'errors.dart';
import 'tokens.dart';

/// Server-side input validation. The Flutter app may validate too, for a
/// better user experience, but these checks are the ones that count.
abstract final class Validate {
  static const roomNameMaxLength = 60;
  static const nicknameMaxLength = 24;

  static final RegExp _whitespace = RegExp(r'\s+');
  static final RegExp _controlChars = RegExp(r'[\u0000-\u001F\u007F]');

  /// Trims and collapses whitespace; 1-60 characters.
  static String roomName(String raw) =>
      _text(raw, field: 'Room name', maxLength: roomNameMaxLength);

  /// Trims and collapses whitespace; 1-24 characters.
  static String nickname(String raw) =>
      _text(raw, field: 'Nickname', maxLength: nicknameMaxLength);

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
    if (_controlChars.hasMatch(value)) {
      throw cpError(
        CampusPulseErrorCode.invalidInput,
        '$field contains invalid characters.',
      );
    }
    return value;
  }
}
