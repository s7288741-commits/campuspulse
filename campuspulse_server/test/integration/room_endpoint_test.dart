import 'dart:convert';

import 'package:campuspulse_server/src/common/tokens.dart';
import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:campuspulse_server/src/rooms/room_codes.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Room endpoint', (sessionBuilder, endpoints) {
    final room = endpoints.room;

    group('createRoom', () {
      test(
        'creates a waiting room with a valid code and a host token',
        () async {
          final created = await room.createRoom(
            sessionBuilder,
            '  Physics 101 ',
          );

          expect(created.state.room.roomName, 'Physics 101');
          expect(created.state.room.status, RoomStatus.waiting);
          expect(RoomCodes.isValidFormat(created.state.room.roomCode), isTrue);
          expect(created.hostToken, matches(RegExp(r'^[A-Za-z0-9_-]{43}$')));
          expect(created.state.viewerRole, ViewerRole.host);
          expect(created.state.viewerParticipantId, isNull);
          expect(created.state.participants, isEmpty);
        },
      );

      test(
        'persists the room and stores only the hash of the host token',
        () async {
          final created = await room.createRoom(sessionBuilder, 'Persisted');
          final session = sessionBuilder.build();

          final row = await Room.db.findById(
            session,
            created.state.room.roomId,
          );
          expect(row, isNotNull);
          expect(row!.roomCode, created.state.room.roomCode);
          expect(row.hostTokenHash, Tokens.hash(created.hostToken));
          expect(row.hostTokenHash, isNot(created.hostToken));
        },
      );

      test('50 rooms get 50 distinct codes', () async {
        final codes = <String>{};
        for (var i = 0; i < 50; i++) {
          codes.add(
            (await room.createRoom(sessionBuilder, 'R$i')).state.room.roomCode,
          );
        }
        expect(codes.length, 50);
      });

      test(
        'empty or too-long room name is invalidInput and nothing is saved',
        () async {
          await expectLater(
            room.createRoom(sessionBuilder, '   '),
            throwsCp(CampusPulseErrorCode.invalidInput),
          );
          await expectLater(
            room.createRoom(sessionBuilder, 'x' * 61),
            throwsCp(CampusPulseErrorCode.invalidInput),
          );
          expect(await Room.db.count(sessionBuilder.build()), 0);
        },
      );

      test(
        'the state sent to the client contains no token or token hash',
        () async {
          final created = await room.createRoom(sessionBuilder, 'Secret check');
          final json = jsonEncode(created.state.toJson());
          expect(json, isNot(contains(created.hostToken)));
          expect(json, isNot(contains(Tokens.hash(created.hostToken))));
        },
      );
    });

    group('createRoom code collisions', () {
      final originalGenerator = RoomCodes.generator;
      tearDown(() => RoomCodes.generator = originalGenerator);

      test('retries with a new code when the code is already taken', () async {
        RoomCodes.generator = () => 'AAAAAA';
        await room.createRoom(sessionBuilder, 'First');

        final queue = ['AAAAAA', 'AAAAAA', 'BBBBBB'];
        RoomCodes.generator = () => queue.removeAt(0);
        final second = await room.createRoom(sessionBuilder, 'Second');

        expect(second.state.room.roomCode, 'BBBBBB');
        expect(queue, isEmpty, reason: 'two collisions, then success');
        expect(await Room.db.count(sessionBuilder.build()), 2);
      });

      test('gives up with an error after too many collisions', () async {
        RoomCodes.generator = () => 'AAAAAA';
        await room.createRoom(sessionBuilder, 'First');
        await expectLater(
          room.createRoom(sessionBuilder, 'Second'),
          throwsA(isA<StateError>()),
        );
        expect(await Room.db.count(sessionBuilder.build()), 1);
      });
    });

    group('joinRoom', () {
      test(
        'registers a participant and returns their token and state',
        () async {
          final created = await room.createRoom(sessionBuilder, 'Join test');
          final code = created.state.room.roomCode;

          final joined = await room.joinRoom(sessionBuilder, code, 'Ada');

          expect(
            joined.participantToken,
            matches(RegExp(r'^[A-Za-z0-9_-]{43}$')),
          );
          expect(joined.state.viewerRole, ViewerRole.participant);
          expect(joined.state.viewerParticipantId, joined.participantId);
          expect(joined.state.participants.map((p) => p.nickname), ['Ada']);

          final row = await Participant.db.findById(
            sessionBuilder.build(),
            joined.participantId,
          );
          expect(row!.roomId, created.state.room.roomId);
          expect(row.tokenHash, Tokens.hash(joined.participantToken));
        },
      );

      test('accepts a lower-case code with spaces (typed by hand)', () async {
        final code = (await room.createRoom(
          sessionBuilder,
          'R',
        )).state.room.roomCode;
        final joined = await room.joinRoom(
          sessionBuilder,
          ' ${code.toLowerCase()} ',
          'Ada',
        );
        expect(joined.state.room.roomCode, code);
      });

      test('two participants each see both, in join order', () async {
        final code = (await room.createRoom(
          sessionBuilder,
          'R',
        )).state.room.roomCode;
        await room.joinRoom(sessionBuilder, code, 'Ada');
        final bob = await room.joinRoom(sessionBuilder, code, 'Bob');
        expect(bob.state.participants.map((p) => p.nickname), ['Ada', 'Bob']);
      });

      test(
        'malformed code is invalidInput; unknown code is roomNotFound',
        () async {
          await expectLater(
            room.joinRoom(sessionBuilder, 'NOPE', 'Ada'),
            throwsCp(CampusPulseErrorCode.invalidInput),
          );
          await expectLater(
            room.joinRoom(sessionBuilder, 'ZZZZZZ', 'Ada'),
            throwsCp(CampusPulseErrorCode.roomNotFound),
          );
        },
      );

      test(
        'invalid nickname is invalidInput and nobody is registered',
        () async {
          final code = (await room.createRoom(
            sessionBuilder,
            'R',
          )).state.room.roomCode;
          await expectLater(
            room.joinRoom(sessionBuilder, code, '  '),
            throwsCp(CampusPulseErrorCode.invalidInput),
          );
          await expectLater(
            room.joinRoom(sessionBuilder, code, 'x' * 25),
            throwsCp(CampusPulseErrorCode.invalidInput),
          );
          expect(await Participant.db.count(sessionBuilder.build()), 0);
        },
      );

      test('duplicate nickname in the same room is nicknameTaken', () async {
        final code = (await room.createRoom(
          sessionBuilder,
          'R',
        )).state.room.roomCode;
        await room.joinRoom(sessionBuilder, code, 'Ada');
        await expectLater(
          room.joinRoom(sessionBuilder, code, '  Ada '),
          throwsCp(CampusPulseErrorCode.nicknameTaken),
        );
        expect(await Participant.db.count(sessionBuilder.build()), 1);
      });

      test('nicknames are compared without case: "ada" after "Ada"', () async {
        final code = (await room.createRoom(
          sessionBuilder,
          'R',
        )).state.room.roomCode;
        await room.joinRoom(sessionBuilder, code, 'Ada');
        for (final other in ['ada', 'ADA', ' aDa ']) {
          await expectLater(
            room.joinRoom(sessionBuilder, code, other),
            throwsCp(CampusPulseErrorCode.nicknameTaken),
            reason: other,
          );
        }
        // The name keeps the spelling the person typed.
        final state = await room.getRoomState(
          sessionBuilder,
          code,
          (await room.joinRoom(sessionBuilder, code, 'Bob')).participantToken,
        );
        expect(
          [for (final p in state.participants) p.nickname],
          ['Ada', 'Bob'],
        );
      });

      test('the same nickname is fine in a different room', () async {
        final a = (await room.createRoom(
          sessionBuilder,
          'A',
        )).state.room.roomCode;
        final b = (await room.createRoom(
          sessionBuilder,
          'B',
        )).state.room.roomCode;
        await room.joinRoom(sessionBuilder, a, 'Ada');
        await room.joinRoom(sessionBuilder, b, 'Ada');
        expect(await Participant.db.count(sessionBuilder.build()), 2);
      });

      test(
        'joining an ended room is roomEnded and nobody is registered',
        () async {
          final created = await room.createRoom(sessionBuilder, 'R');
          final session = sessionBuilder.build();
          final row = await Room.db.findById(
            session,
            created.state.room.roomId,
          );
          await Room.db.updateRow(
            session,
            row!.copyWith(status: RoomStatus.ended),
          );

          await expectLater(
            room.joinRoom(sessionBuilder, created.state.room.roomCode, 'Ada'),
            throwsCp(CampusPulseErrorCode.roomEnded),
          );
          expect(await Participant.db.count(session), 0);
        },
      );

      test('the join response contains no token hash', () async {
        final code = (await room.createRoom(
          sessionBuilder,
          'R',
        )).state.room.roomCode;
        final joined = await room.joinRoom(sessionBuilder, code, 'Ada');
        final json = jsonEncode(joined.state.toJson());
        expect(json, isNot(contains(Tokens.hash(joined.participantToken))));
      });
    });

    group('getRoomState (late join / reconnect) and authorization', () {
      test(
        'host and participant both get the persisted state with their role',
        () async {
          final created = await room.createRoom(sessionBuilder, 'R');
          final code = created.state.room.roomCode;
          final ada = await room.joinRoom(sessionBuilder, code, 'Ada');
          await room.joinRoom(sessionBuilder, code, 'Bob');

          final hostView = await room.getRoomState(
            sessionBuilder,
            code,
            created.hostToken,
          );
          expect(hostView.viewerRole, ViewerRole.host);
          expect(hostView.participants.map((p) => p.nickname), ['Ada', 'Bob']);

          // A "reconnecting" participant only has their stored token.
          final adaView = await room.getRoomState(
            sessionBuilder,
            code,
            ada.participantToken,
          );
          expect(adaView.viewerRole, ViewerRole.participant);
          expect(adaView.viewerParticipantId, ada.participantId);
          expect(adaView.participants.length, 2);
        },
      );

      test('forged, empty or oversized token is unauthorized', () async {
        final code = (await room.createRoom(
          sessionBuilder,
          'R',
        )).state.room.roomCode;
        for (final token in [Tokens.generate(), '', 'x' * 500]) {
          await expectLater(
            room.getRoomState(sessionBuilder, code, token),
            throwsCp(CampusPulseErrorCode.unauthorized),
          );
        }
      });

      test('a token hash cannot be used as a token', () async {
        final created = await room.createRoom(sessionBuilder, 'R');
        await expectLater(
          room.getRoomState(
            sessionBuilder,
            created.state.room.roomCode,
            Tokens.hash(created.hostToken),
          ),
          throwsCp(CampusPulseErrorCode.unauthorized),
        );
      });

      test('cross-room: tokens from room A are rejected in room B', () async {
        final a = await room.createRoom(sessionBuilder, 'A');
        final b = await room.createRoom(sessionBuilder, 'B');
        final adaInA = await room.joinRoom(
          sessionBuilder,
          a.state.room.roomCode,
          'Ada',
        );
        final codeB = b.state.room.roomCode;

        await expectLater(
          room.getRoomState(sessionBuilder, codeB, adaInA.participantToken),
          throwsCp(CampusPulseErrorCode.unauthorized),
        );
        await expectLater(
          room.getRoomState(sessionBuilder, codeB, a.hostToken),
          throwsCp(CampusPulseErrorCode.unauthorized),
        );
      });

      test('an ended room can still be read by its members', () async {
        final created = await room.createRoom(sessionBuilder, 'R');
        final session = sessionBuilder.build();
        final row = await Room.db.findById(session, created.state.room.roomId);
        await Room.db.updateRow(
          session,
          row!.copyWith(status: RoomStatus.ended),
        );

        final state = await room.getRoomState(
          sessionBuilder,
          created.state.room.roomCode,
          created.hostToken,
        );
        expect(state.room.status, RoomStatus.ended);
      });
    });
  });
}
