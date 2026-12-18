import 'package:campuspulse_server/src/common/tokens.dart';
import 'package:campuspulse_server/src/common/validation.dart';
import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:campuspulse_server/src/rooms/room_codes.dart';
import 'package:test/test.dart';

import '../integration/test_helpers.dart';

void main() {
  group('Tokens', () {
    test('are 43 URL-safe characters (32 random bytes)', () {
      final token = Tokens.generate();
      expect(token, matches(RegExp(r'^[A-Za-z0-9_-]{43}$')));
    });

    test('are unique across 10,000 generations', () {
      final tokens = {for (var i = 0; i < 10000; i++) Tokens.generate()};
      expect(tokens.length, 10000);
    });

    test('hash is deterministic 64-char hex and differs from the token', () {
      final token = Tokens.generate();
      expect(Tokens.hash(token), Tokens.hash(token));
      expect(Tokens.hash(token), matches(RegExp(r'^[0-9a-f]{64}$')));
      expect(Tokens.hash(token), isNot(token));
    });

    test('constantTimeEquals compares correctly', () {
      expect(Tokens.constantTimeEquals('abc', 'abc'), isTrue);
      expect(Tokens.constantTimeEquals('abc', 'abd'), isFalse);
      expect(Tokens.constantTimeEquals('abc', 'abcd'), isFalse);
    });
  });

  group('RoomCodes', () {
    test('generated codes are 6 chars from the unambiguous alphabet', () {
      for (var i = 0; i < 1000; i++) {
        final code = RoomCodes.next();
        expect(RoomCodes.isValidFormat(code), isTrue, reason: code);
        expect(code, isNot(matches(RegExp('[01OI]'))));
      }
    });

    test('format check rejects wrong length and look-alike characters', () {
      expect(RoomCodes.isValidFormat('ABC23'), isFalse);
      expect(RoomCodes.isValidFormat('ABC2345'), isFalse);
      expect(RoomCodes.isValidFormat('ABCDE0'), isFalse);
      expect(RoomCodes.isValidFormat('abcdef'), isFalse);
    });
  });

  group('Validate', () {
    test('room code is normalised to upper case without spaces', () {
      expect(Validate.roomCode('  k7qm2x '), 'K7QM2X');
    });

    test('bad room code format is invalidInput', () {
      expect(
        () => Validate.roomCode('K7Q'),
        throwsCp(CampusPulseErrorCode.invalidInput),
      );
    });

    test('nickname is trimmed and inner whitespace collapsed', () {
      expect(Validate.nickname('  Ada \t  Lovelace  '), 'Ada Lovelace');
    });

    test('empty / whitespace-only nickname is invalidInput', () {
      expect(
        () => Validate.nickname('   '),
        throwsCp(CampusPulseErrorCode.invalidInput),
      );
    });

    test('nickname length limit counts characters, not bytes', () {
      expect(Validate.nickname('é' * 24), 'é' * 24);
      expect(
        () => Validate.nickname('a' * 25),
        throwsCp(CampusPulseErrorCode.invalidInput),
      );
    });

    test('control characters are rejected', () {
      expect(
        () => Validate.nickname('bad\u0000name'),
        throwsCp(CampusPulseErrorCode.invalidInput),
      );
    });

    test('room name over 60 characters is invalidInput', () {
      expect(
        () => Validate.roomName('x' * 61),
        throwsCp(CampusPulseErrorCode.invalidInput),
      );
    });

    test('empty or oversized token is unauthorized', () {
      expect(
        () => Validate.token(''),
        throwsCp(CampusPulseErrorCode.unauthorized),
      );
      expect(
        () => Validate.token('x' * 129),
        throwsCp(CampusPulseErrorCode.unauthorized),
      );
    });
  });
}
