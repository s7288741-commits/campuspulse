import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('room.previewRoom and room descriptions', (
    sessionBuilder,
    endpoints,
  ) {
    final room = endpoints.room;

    test('description is optional, trimmed, and returned', () async {
      final plain = await room.createRoom(sessionBuilder, 'No description');
      expect(plain.state.room.description, isNull);

      final blank = await room.createRoom(
        sessionBuilder,
        'Blank description',
        description: '   ',
      );
      expect(blank.state.room.description, isNull);

      final described = await room.createRoom(
        sessionBuilder,
        'Lecture 5',
        description: '  Bring   your\nlaptop  ',
      );
      expect(described.state.room.description, 'Bring your laptop');
    });

    test(
      'description over 140 characters or with hidden characters is refused',
      () async {
        await expectLater(
          room.createRoom(sessionBuilder, 'Too long', description: 'x' * 141),
          throwsCp(CampusPulseErrorCode.invalidInput),
        );
        await expectLater(
          room.createRoom(sessionBuilder, 'Hidden', description: 'a\u202Eb'),
          throwsCp(CampusPulseErrorCode.invalidInput),
        );
        final ok = await room.createRoom(
          sessionBuilder,
          'Exactly 140',
          description: 'x' * 140,
        );
        expect(ok.state.room.description!.length, 140);
      },
    );

    test('preview: public fields only, no credential needed', () async {
      final created = await room.createRoom(
        sessionBuilder,
        'Physics 101',
        description: 'Week 3',
      );
      final code = created.state.room.roomCode;
      final info = await room.previewRoom(sessionBuilder, code.toLowerCase());
      expect(info.roomName, 'Physics 101');
      expect(info.description, 'Week 3');
      expect(info.status, RoomStatus.waiting);
      // Only public keys; anything new here must be reviewed on purpose.
      expect(
        info.toJson().keys.toSet().difference({'__className__'}),
        {
          'roomId',
          'roomCode',
          'roomName',
          'description',
          'status',
          'createdAt',
          // Public on purpose: the join screen says when a room is locked.
          'locked',
        },
      );
      final json = info.toJson().toString();
      expect(json.contains(created.hostToken), isFalse);
      expect(json.toLowerCase().contains('hash'), isFalse);
    });

    test('preview of an unknown or malformed code', () async {
      await expectLater(
        room.previewRoom(sessionBuilder, 'ZZZZZZ'),
        throwsCp(CampusPulseErrorCode.roomNotFound),
      );
      await expectLater(
        room.previewRoom(sessionBuilder, 'abc'),
        throwsCp(CampusPulseErrorCode.invalidInput),
      );
    });

    test('preview shows an ended room as ended', () async {
      final created = await room.createRoom(sessionBuilder, 'Over soon');
      await room.endRoom(
        sessionBuilder,
        created.state.room.roomCode,
        created.hostToken,
      );
      final info = await room.previewRoom(
        sessionBuilder,
        created.state.room.roomCode,
      );
      expect(info.status, RoomStatus.ended);
      expect(info.endedAt, isNotNull);
    });
  });
}
