import 'package:serverpod/serverpod.dart';

import '../common/errors.dart';
import '../common/room_access.dart';
import '../common/tokens.dart';
import '../common/validation.dart';
import '../generated/protocol.dart';
import '../polls/poll_views.dart';
import '../votes/vote_service.dart';
import 'room_codes.dart';

/// Room business logic. Endpoints stay thin and call into here.
abstract final class RoomService {
  /// How many room codes to try before giving up. With ~1 billion codes a
  /// single collision is already rare; eight in a row means something is
  /// badly wrong, so we fail loudly instead of looping forever.
  static const maxCodeAttempts = 8;

  static Future<RoomCreated> create(Session session, String roomName) async {
    final name = Validate.roomName(roomName);
    final hostToken = Tokens.generate();
    final hostTokenHash = Tokens.hash(hostToken);

    for (var attempt = 1; attempt <= maxCodeAttempts; attempt++) {
      try {
        // The unique index on room_code is the real guarantee: if two hosts
        // draw the same code at the same moment, exactly one insert wins.
        final room = await Room.db.insertRow(
          session,
          Room(
            roomCode: RoomCodes.next(),
            roomName: name,
            hostTokenHash: hostTokenHash,
            status: RoomStatus.waiting,
            createdAt: DateTime.now().toUtc(),
          ),
        );
        return RoomCreated(
          hostToken: hostToken,
          state: await buildState(session, room, ViewerRole.host, null),
        );
      } on DatabaseUniqueViolationException catch (e) {
        if (e.constraintName != 'room_code_unique_idx') rethrow;
        session.log(
          'Room code collision (attempt $attempt of $maxCodeAttempts); retrying.',
          level: LogLevel.warning,
        );
      }
    }
    throw StateError(
      'Could not allocate a unique room code after $maxCodeAttempts attempts.',
    );
  }

  static Future<JoinResult> join(
    Session session,
    String roomCode,
    String nickname,
  ) async {
    final room = await Access.findRoom(session, roomCode);
    final name = Validate.nickname(nickname);
    if (room.status == RoomStatus.ended) {
      throw cpError(
        CampusPulseErrorCode.roomEnded,
        'This room has ended.',
      );
    }

    final token = Tokens.generate();
    final Participant participant;
    try {
      participant = await Participant.db.insertRow(
        session,
        Participant(
          roomId: room.id!,
          nickname: name,
          tokenHash: Tokens.hash(token),
          joinedAt: DateTime.now().toUtc(),
        ),
      );
    } on DatabaseUniqueViolationException catch (e) {
      // The unique (roomId, nickname) index also covers two people picking
      // the same name at the same instant.
      if (e.constraintName == 'participant_room_nickname_unique_idx') {
        throw cpError(
          CampusPulseErrorCode.nicknameTaken,
          'The nickname "$name" is already taken in this room.',
        );
      }
      rethrow;
    }

    return JoinResult(
      participantToken: token,
      participantId: participant.id!,
      state: await buildState(
        session,
        room,
        ViewerRole.participant,
        participant.id,
      ),
    );
  }

  static Future<RoomState> getState(
    Session session,
    String roomCode,
    String token,
  ) async {
    final access = await Access.member(session, roomCode, token);
    return buildState(
      session,
      access.room,
      access.role,
      access.participant?.id,
    );
  }

  /// Reads the current state from PostgreSQL (the source of truth).
  static Future<RoomState> buildState(
    Session session,
    Room room,
    ViewerRole viewerRole,
    int? viewerParticipantId,
  ) async {
    final participants = await Participant.db.find(
      session,
      where: (t) => t.roomId.equals(room.id!),
      orderBy: (t) => t.id,
    );
    final polls = await PollViews.forRoom(session, room.id!);
    final currentPoll = PollViews.current(polls);
    final (int, int?)? progress = currentPoll == null
        ? null
        : await VoteService.progress(
            session,
            currentPoll.pollId,
            viewerParticipantId,
          );
    return RoomState(
      room: toInfo(room),
      viewerRole: viewerRole,
      viewerParticipantId: viewerParticipantId,
      currentPoll: currentPoll,
      currentPollTotalVotes: progress?.$1,
      viewerVoteOptionId: progress?.$2,
      // Drafts are host-only: participants must not see upcoming questions.
      polls: viewerRole == ViewerRole.host ? polls : null,
      participants: [
        for (final p in participants)
          ParticipantInfo(
            participantId: p.id!,
            nickname: p.nickname,
            joinedAt: p.joinedAt,
          ),
      ],
    );
  }

  static RoomInfo toInfo(Room room) => RoomInfo(
    roomId: room.id!,
    roomCode: room.roomCode,
    roomName: room.roomName,
    status: room.status,
    createdAt: room.createdAt,
    endedAt: room.endedAt,
  );
}
