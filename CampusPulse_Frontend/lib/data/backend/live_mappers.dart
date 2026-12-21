import 'package:campuspulse_client/campuspulse_client.dart' as api;

import '../models.dart';

/// Converts server types (generated client) into the app's models.
///
/// Server ids are ints; the app's models use strings, so every id is the
/// server id written as text. Nothing here invents data: a field the
/// server did not send stays empty or zero.
abstract final class LiveMappers {
  static String id(int value) => value.toString();

  static RoomStatus roomStatus(api.RoomStatus s) => switch (s) {
    api.RoomStatus.waiting => RoomStatus.waiting,
    api.RoomStatus.live => RoomStatus.live,
    api.RoomStatus.ended => RoomStatus.ended,
  };

  static Room room(api.RoomInfo r, {int participantCount = 0}) => Room(
    id: id(r.roomId),
    name: r.roomName,
    code: r.roomCode,
    description: r.description ?? '',
    status: roomStatus(r.status),
    createdAt: r.createdAt.toLocal(),
    participantCount: participantCount,
    locked: r.locked,
  );

  static Participant participant(int roomId, api.ParticipantInfo p) =>
      Participant(
        id: id(p.participantId),
        roomId: id(roomId),
        nickname: p.nickname,
        joinedAt: p.joinedAt.toLocal(),
      );

  /// `active` is called `live` in the app. The server already reports an
  /// active poll whose time ran out as `closed`.
  static PollStatus pollStatus(api.PollStatus s) => switch (s) {
    api.PollStatus.draft => PollStatus.draft,
    api.PollStatus.active => PollStatus.live,
    api.PollStatus.closed => PollStatus.closed,
    api.PollStatus.revealed => PollStatus.revealed,
  };

  static PollTimer? timer(api.PollTimerInfo? t) => t == null
      ? null
      : PollTimer(
          durationMs: t.durationMs,
          endsAt: t.endsAt?.toUtc(),
          pausedRemainingMs: t.pausedRemainingMs,
        );

  /// A poll with per-option counts from [results] when the viewer may see
  /// them (host always, participants after the reveal). Otherwise every
  /// option shows 0 and [totalVotes] carries the "N votes in" number.
  static Poll poll(
    int roomId,
    api.PollInfo p, {
    api.PollResults? results,
    int? totalVotes,
  }) {
    final counts = <int, int>{
      if (results != null && results.pollId == p.pollId)
        for (final o in results.options) o.optionId: o.votes,
    };
    final options = [...p.options]
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    return Poll(
      id: id(p.pollId),
      roomId: id(roomId),
      question: p.question,
      status: pollStatus(p.status),
      createdAt: (p.startedAt ?? p.createdAt).toLocal(),
      eligible: p.eligibleCount,
      timer: timer(p.timer),
      reportedTotal: results?.pollId == p.pollId
          ? results!.totalVotes
          : totalVotes,
      options: [
        for (final o in options)
          PollOption(
            id: id(o.optionId),
            label: o.optionText,
            votes: counts[o.optionId] ?? 0,
          ),
      ],
    );
  }

  /// Keeps what the device already knew that a newer server message leaves
  /// out: counts the viewer was allowed to see, and the higher vote total
  /// (vote events can arrive out of order; votes are never removed).
  static Poll merge(Poll? known, Poll incoming, {bool hasCounts = false}) {
    if (known == null) return incoming;
    final total = incoming.totalVotes >= known.totalVotes
        ? incoming.reportedTotal
        : known.totalVotes;
    return incoming.copyWith(
      options: hasCounts ? incoming.options : known.options,
      reportedTotal: total,
    );
  }

  static QuestionStatus questionStatus(api.QuestionStatus s) => switch (s) {
    api.QuestionStatus.pending => QuestionStatus.pending,
    api.QuestionStatus.approved => QuestionStatus.approved,
    api.QuestionStatus.answered => QuestionStatus.answered,
    api.QuestionStatus.rejected => QuestionStatus.rejected,
    api.QuestionStatus.hidden => QuestionStatus.hidden,
  };

  /// [viewerUpvoted] falls back to [knownUpvoted]: stream events leave it
  /// null because they go to many people at once.
  static Question question(
    int roomId,
    api.QuestionInfo q, {
    bool? knownUpvoted,
  }) => Question(
    id: id(q.questionId),
    roomId: id(roomId),
    authorId: id(q.authorParticipantId),
    authorNickname: q.authorNickname,
    text: q.text,
    status: questionStatus(q.status),
    createdAt: q.createdAt.toLocal(),
    pinned: q.pinned,
    upvoteCount: q.upvotes,
    viewerUpvoted: q.viewerUpvoted ?? knownUpvoted ?? false,
  );
}
