import 'package:serverpod/serverpod.dart';

import '../common/errors.dart';
import '../common/room_access.dart';
import '../common/validation.dart';
import '../generated/protocol.dart';
import '../realtime/room_events.dart';
import 'qa_views.dart';
import 'question_rules.dart';

/// Q&A business logic.
///
/// Every write runs in a transaction that
///   1. locks the room row FOR SHARE: the room cannot end half-way, and
///      votes (also FOR SHARE) are not blocked;
///   2. takes a per-room transaction lock for Q&A, so Q&A writes in one
///      room run one after the other. That is what makes the duplicate,
///      "3 pending" and "3 pinned" limits hold under double-taps.
abstract final class QaService {
  static const _upvoteIndex = 'question_upvote_unique_idx';

  /// Participant asks a question. It starts `pending`.
  static Future<QuestionInfo> submit(
    Session session,
    String roomCode,
    String participantToken,
    String text,
  ) async {
    final access = await Access.participant(
      session,
      roomCode,
      participantToken,
    );
    final me = access.participant!;
    final clean = Validate.questionText(text);
    final key = QuestionRules.key(clean);

    final info = await session.db.transaction((tx) async {
      final room = await _lockForQa(session, access.room.id!, tx);
      await Access.stillMember(session, me, tx);

      final same = await Question.db.find(
        session,
        where: (t) => t.roomId.equals(room.id!) & t.textKey.equals(key),
        transaction: tx,
      );
      if (same.any((q) => QuestionRules.countsForDuplicates(q.status))) {
        throw cpError(
          CampusPulseErrorCode.duplicateQuestion,
          'Someone already asked this question.',
        );
      }
      final pending = await Question.db.count(
        session,
        where: (t) =>
            t.authorParticipantId.equals(me.id!) &
            t.status.equals(QuestionStatus.pending),
        transaction: tx,
      );
      if (pending >= QuestionRules.maxPendingPerParticipant) {
        throw cpError(
          CampusPulseErrorCode.tooManyPending,
          'You have ${QuestionRules.maxPendingPerParticipant} questions '
          'waiting for the host. Wait until one is answered.',
        );
      }
      final q = await Question.db.insertRow(
        session,
        Question(
          roomId: room.id!,
          authorParticipantId: me.id!,
          text: clean,
          textKey: key,
          status: QuestionStatus.pending,
          pinned: false,
          createdAt: DateTime.now().toUtc(),
        ),
        transaction: tx,
      );
      return QaViews.toInfo(q, me.nickname, 0);
    });

    // Pending: the host and the author only.
    await RoomEvents.announce(session, access.room.id!, () async {
      final event = RoomEvent(
        type: RoomEventType.questionSubmitted,
        roomId: access.room.id!,
        question: info,
        questionId: info.questionId,
      );
      return RoomBroadcast(
        hostEvent: event,
        authorParticipantId: me.id,
        authorEvent: event,
      );
    });
    return info.copyWith(viewerUpvoted: false);
  }

  /// Questions the caller may see (host: all).
  static Future<List<QuestionInfo>> list(
    Session session,
    String roomCode,
    String token,
  ) async {
    final access = await Access.member(session, roomCode, token);
    return QaViews.forViewer(
      session,
      access.room.id!,
      access.role,
      access.participant?.id,
    );
  }

  /// Participant upvotes a public question of someone else, once.
  static Future<QuestionInfo> upvote(
    Session session,
    String roomCode,
    String participantToken,
    int questionId,
  ) async {
    final access = await Access.participant(
      session,
      roomCode,
      participantToken,
    );
    final me = access.participant!;

    final QuestionInfo info;
    try {
      info = await session.db.transaction((tx) async {
        final room = await _lockForQa(session, access.room.id!, tx);
        await Access.stillMember(session, me, tx);
        final q = await _questionInRoom(session, questionId, room.id!, tx);
        // Not public = does not exist for this participant (no hint that a
        // hidden or pending question is there).
        if (!QuestionRules.isPublic(q.status)) throw _notFound();
        if (q.authorParticipantId == me.id) {
          throw cpError(
            CampusPulseErrorCode.ownQuestion,
            'You cannot upvote your own question.',
          );
        }
        final existing = await QuestionUpvote.db.findFirstRow(
          session,
          where: (t) =>
              t.questionId.equals(q.id!) & t.participantId.equals(me.id!),
          transaction: tx,
        );
        if (existing != null) throw _alreadyUpvoted();
        await QuestionUpvote.db.insertRow(
          session,
          QuestionUpvote(
            questionId: q.id!,
            participantId: me.id!,
            createdAt: DateTime.now().toUtc(),
          ),
          transaction: tx,
        );
        return QaViews.one(session, q, transaction: tx);
      });
    } on DatabaseUniqueViolationException catch (e) {
      if (e.constraintName == _upvoteIndex) throw _alreadyUpvoted();
      rethrow;
    }

    await RoomEvents.announce(
      session,
      access.room.id!,
      () async => RoomEvents.toEveryone(
        RoomEvent(
          type: RoomEventType.questionChanged,
          roomId: access.room.id!,
          question: info,
          questionId: info.questionId,
        ),
      ),
    );
    return info.copyWith(viewerUpvoted: true);
  }

  /// Host moderates a question (see [QuestionAction] for the rules).
  static Future<QuestionInfo> moderate(
    Session session,
    String roomCode,
    String hostToken,
    int questionId,
    QuestionAction action,
  ) async {
    final room = await Access.host(session, roomCode, hostToken);

    final (Question before, QuestionInfo after) = await session.db.transaction((
      tx,
    ) async {
      final current = await _lockForQa(session, room.id!, tx);
      final q = await _questionInRoom(session, questionId, current.id!, tx);
      final pinned = action == QuestionAction.pin
          ? await Question.db.count(
              session,
              where: (t) =>
                  t.roomId.equals(current.id!) & t.pinned.equals(true),
              transaction: tx,
            )
          : 0;
      final changed = QuestionRules.apply(
        q,
        action,
        DateTime.now().toUtc(),
        pinnedInRoom: pinned,
      );
      final saved = await Question.db.updateRow(
        session,
        changed,
        transaction: tx,
      );
      return (q, await QaViews.one(session, saved, transaction: tx));
    });

    await RoomEvents.announce(session, room.id!, () async {
      final full = RoomEvent(
        type: RoomEventType.questionChanged,
        roomId: room.id!,
        question: after,
        questionId: after.questionId,
      );
      final RoomEvent? forOthers;
      if (QuestionRules.isPublic(after.status)) {
        forOthers = full;
      } else if (QuestionRules.isPublic(before.status)) {
        // It was public and now is not: others drop it. Id only.
        forOthers = RoomEvent(
          type: RoomEventType.questionRemoved,
          roomId: room.id!,
          questionId: after.questionId,
        );
      } else {
        forOthers = null; // pending -> rejected: others never saw it.
      }
      return RoomBroadcast(
        hostEvent: full,
        publicEvent: forOthers,
        authorParticipantId: after.authorParticipantId,
        authorEvent: full,
      );
    });
    return after;
  }

  // ----------------------------------------------------------- internals --

  /// Room row FOR SHARE (refuses an ended room), then the room's Q&A lock.
  static Future<Room> _lockForQa(
    Session session,
    int roomId,
    Transaction tx,
  ) async {
    final room = await Room.db.findById(
      session,
      roomId,
      transaction: tx,
      lockMode: LockMode.forShare,
    );
    if (room == null) {
      throw cpError(CampusPulseErrorCode.roomNotFound, 'Room not found.');
    }
    if (room.status == RoomStatus.ended) {
      throw cpError(CampusPulseErrorCode.roomEnded, 'This room has ended.');
    }
    // Held until this transaction ends. Key: "QA" in the high bits, the
    // room id in the low bits, so rooms never block each other.
    await session.db.unsafeExecute(
      'SELECT pg_advisory_xact_lock(@key)',
      parameters: QueryParameters.named({'key': (0x5141 << 32) + roomId}),
      transaction: tx,
    );
    return room;
  }

  static Future<Question> _questionInRoom(
    Session session,
    int questionId,
    int roomId,
    Transaction tx,
  ) async {
    final q = await Question.db.findFirstRow(
      session,
      where: (t) => t.id.equals(questionId) & t.roomId.equals(roomId),
      transaction: tx,
    );
    if (q == null) throw _notFound();
    return q;
  }

  static CampusPulseException _notFound() => cpError(
    CampusPulseErrorCode.questionNotFound,
    'No such question in this room.',
  );

  static CampusPulseException _alreadyUpvoted() => cpError(
    CampusPulseErrorCode.alreadyUpvoted,
    'You already upvoted this question.',
  );
}
