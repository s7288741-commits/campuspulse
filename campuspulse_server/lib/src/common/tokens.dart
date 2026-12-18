import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Server-issued credentials for hosts and participants.
///
/// A token is 32 bytes (256 bits) from a cryptographically secure random
/// generator, encoded as URL-safe base64. Only its SHA-256 hash is stored.
/// Because tokens are long and random (unlike passwords), a plain SHA-256 is
/// enough: they cannot be brute-forced, so no salt or slow hash is needed.
abstract final class Tokens {
  static final Random _random = Random.secure();

  /// Maximum accepted length of a token sent by a client.
  static const maxLength = 128;

  /// Creates a new random token (43 characters).
  static String generate() {
    final bytes = List<int>.generate(32, (_) => _random.nextInt(256));
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  /// SHA-256 of [token] as lowercase hex. This is what the database stores.
  static String hash(String token) =>
      sha256.convert(utf8.encode(token)).toString();

  /// Compares two strings in time independent of where they differ, so a
  /// response-time measurement cannot reveal how much of a hash matched.
  static bool constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
