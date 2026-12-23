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

  static PollKind kind(api.PollKind k) => switch (k) {
    api.PollKind.choice => PollKind.choice,
    api.PollKind.multiChoice => PollKind.multiChoice,
    api.PollKind.rating => PollKind.rating,
    api.PollKind.wordCloud => PollKind.wordCloud,
    api.PollKind.quiz => PollKind.quiz,
  };

  static api.PollKind apiKind(PollKind k) => switch (k) {
    PollKind.choice => api.PollKind.choice,
    PollKind.multiChoice => api.PollKind.multiChoice,
    PollKind.rating => api.PollKind.rating,
    PollKind.wordCloud => api.PollKind.wordCloud,
    PollKind.quiz => api.PollKind.quiz,
  };

  static List<WordCount> words(api.PollResults r) => [
    for (final w in r.words ?? const <api.WordCount>[])
      WordCount(w.word, w.count),
  ];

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
    final mine = results != null && results.pollId == p.pollId;
    final counts = <int, int>{
      if (mine)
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
      queuePosition: p.queuePosition,
      timer: timer(p.timer),
      kind: kind(p.kind),
      average: mine ? results.average : null,
      words: mine ? words(results) : const [],
      reportedTotal: mine ? results.totalVotes : totalVotes,
      options: [
        for (final o in options)
          PollOption(
            id: id(o.optionId),
            label: o.optionText,
            votes: counts[o.optionId] ?? 0,
            isCorrect: o.isCorrect,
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
      // Counts the viewer already saw are kept; whether an option is the
      // right answer always comes from the newest server message.
      options: hasCounts
          ? incoming.options
          : [
              for (final o in incoming.options)
                PollOption(
                  id: o.id,
                  label: o.label,
                  votes: _votesOf(known, o.id),
                  isCorrect: o.isCorrect,
                ),
            ],
      reportedTotal: total,
      average: hasCounts ? null : known.average,
      words: hasCounts ? null : known.words,
    );
  }

  static int _votesOf(Poll p, String optionId) {
    for (final o in p.options) {
      if (o.id == optionId) return o.votes;
    }
    return 0;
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
