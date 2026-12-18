import 'dart:math';

/// Generates and checks the short codes people type or scan to join a room.
abstract final class RoomCodes {
  /// 32 characters: A-Z and 2-9 without the look-alikes 0/O and 1/I.
  static const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  /// 32^6 = about 1.07 billion possible codes.
  static const length = 6;

  static final Random _random = Random.secure();
  static final RegExp _format = RegExp('^[$alphabet]{$length}\$');

  /// Source of new codes. Tests replace it to force collisions; production
  /// code must never change it.
  static String Function() generator = _randomCode;

  /// Returns a new candidate code. Uniqueness is guaranteed by the database
  /// (unique index), not here: callers retry on a collision.
  static String next() => generator();

  /// Whether [code] has the right shape (already upper-cased).
  static bool isValidFormat(String code) => _format.hasMatch(code);

  static String _randomCode() => String.fromCharCodes(
    List.generate(
      length,
      (_) => alphabet.codeUnitAt(_random.nextInt(alphabet.length)),
    ),
  );
}
