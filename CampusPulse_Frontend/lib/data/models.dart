/// Frontend domain models. Mirrors what the Serverpod backend will expose
/// later; swap these for generated client types at integration time.
library;

import '../core/utils/plural.dart';

enum UserRole { none, host, participant }

enum RoomStatus { waiting, live, ended }

enum PollStatus { draft, live, revealed, closed }

/// What a poll asks for (decided by the host, enforced by the server).
enum PollKind {
  choice('Single choice'),
  multiChoice('Multiple answers'),
  rating('Rating scale'),
  wordCloud('Word cloud'),
  quiz('Quiz');

  const PollKind(this.label);
  final String label;

  /// Answered by picking options (everything but the word cloud).
  bool get hasOptions => this != PollKind.wordCloud;
}

/// How many people gave one word-cloud answer.
class WordCount {
  const WordCount(this.word, this.count);
  final String word;
  final int count;
}

class Room {
  const Room({
    required this.id,
    required this.name,
    required this.code,
    required this.status,
    required this.createdAt,
    this.description = '',
    this.participantCount = 0,
    this.locked = false,
  });

  final String id;
  final String name;
  final String code;
  final String description;
  final RoomStatus status;
  final DateTime createdAt;

  /// Only used for ended rooms; live rooms count from the participants list.
  final int participantCount;

  /// Locked by the host: new people cannot join (live mode).
  final bool locked;

  Room copyWith({RoomStatus? status, int? participantCount, bool? locked}) =>
      Room(
        id: id,
        name: name,
        code: code,
        description: description,
        status: status ?? this.status,
        createdAt: createdAt,
        participantCount: participantCount ?? this.participantCount,
        locked: locked ?? this.locked,
      );
}

class Participant {
  const Participant({
    required this.id,
    required this.roomId,
    required this.nickname,
    required this.joinedAt,
    this.hasVoted = false,
  });

  final String id;
  final String roomId;
  final String nickname;
  final DateTime joinedAt;
  final bool hasVoted;

  Participant copyWith({bool? hasVoted}) => Participant(
    id: id,
    roomId: roomId,
    nickname: nickname,
    joinedAt: joinedAt,
    hasVoted: hasVoted ?? this.hasVoted,
  );
}

class PollOption {
  const PollOption({
    required this.id,
    required this.label,
    this.votes = 0,
    this.isCorrect,
  });

  final String id;
  final String label;
  final int votes;

  /// Quiz only, and only after the reveal (the server sends nothing before).
  final bool? isCorrect;

  PollOption copyWith({String? label, int? votes}) => PollOption(
    id: id,
    label: label ?? this.label,
    votes: votes ?? this.votes,
    isCorrect: isCorrect,
  );
}

class Poll {
  const Poll({
    required this.id,
    required this.roomId,
    required this.question,
    required this.options,
    required this.status,
    required this.createdAt,
    this.eligible = 0,
    this.timer,
    this.reportedTotal,
    this.kind = PollKind.choice,
    this.average,
    this.words = const [],
    this.queuePosition = 0,
  });

  /// Saved polls: place in the host's queue, lowest first.
  final int queuePosition;

  final PollKind kind;

  /// Rating polls: mean answer, once the viewer may see results.
  final double? average;

  /// Word-cloud polls: the most given answers, once the viewer may see
  /// results (most first).
  final List<WordCount> words;

  final String id;
  final String roomId;
  final String question;
  final List<PollOption> options;
  final PollStatus status;
  final DateTime createdAt;

  /// Participants in the room when the poll launched.
  final int eligible;

  /// Voting window, or null for an untimed poll. Authoritative on the server.
  final PollTimer? timer;

  /// Vote total reported by the server when per-option counts are hidden
  /// (participants before the reveal see only "N votes in"). Null locally.
  final int? reportedTotal;

  /// People who answered. In a multiChoice poll one person can count for
  /// several options, so only the server's number is used there.
  int get totalVotes {
    if (kind == PollKind.multiChoice || kind == PollKind.wordCloud) {
      return reportedTotal ?? 0;
    }
    final counted = options.fold(0, (sum, o) => sum + o.votes);
    final reported = reportedTotal ?? 0;
    return reported > counted ? reported : counted;
  }

  /// The option with the most votes, or null while nobody has voted.
  PollOption? get leading {
    if (totalVotes == 0 || options.isEmpty) return null;
    return options.reduce((a, b) => b.votes > a.votes ? b : a);
  }

  /// All options tied for the most votes (empty while nobody has voted).
  /// The most given answer in one line, ties included. Null with no answers.
  String? get topAnswer {
    final top = kind == PollKind.wordCloud
        ? [
            for (final w in words)
              if (w.count == words.first.count) w.word,
          ]
        : [for (final o in leaders) o.label];
    return switch (top.length) {
      0 => null,
      1 => top.single,
      2 || 3 => '${top.join(' & ')} (tie)',
      final n => '${plural(n, 'answer')} tied',
    };
  }

  List<PollOption> get leaders {
    if (totalVotes == 0 || options.isEmpty) return const [];
    final top = options.map((o) => o.votes).reduce((a, b) => a > b ? a : b);
    return [
      for (final o in options)
        if (o.votes == top) o,
    ];
  }

  /// Share of the room that voted, 0..1.
  double get participation {
    final base = eligible > totalVotes ? eligible : totalVotes;
    return base == 0 ? 0 : totalVotes / base;
  }

  /// Readable form of an answer this device stored for this poll: the
  /// option label(s), or the words typed for a word cloud.
  String answerLabel(String stored) {
    if (kind == PollKind.wordCloud) return '\u201c$stored\u201d';
    final ids = stored.split(',');
    return [
      for (final o in options)
        if (ids.contains(o.id)) o.label,
    ].join(', ');
  }

  /// The right answer of a revealed quiz, or null.
  PollOption? get correctOption {
    for (final o in options) {
      if (o.isCorrect ?? false) return o;
    }
    return null;
  }

  /// Share of votes for [option], 0..1. In a multiChoice poll: share of
  /// the people who answered (the shares can add up to more than 1).
  double share(PollOption option) =>
      totalVotes == 0 ? 0 : option.votes / totalVotes;

  Poll copyWith({
    PollStatus? status,
    List<PollOption>? options,
    PollTimer? timer,
    bool clearTimer = false,
    int? reportedTotal,
    double? average,
    List<WordCount>? words,
  }) => Poll(
    id: id,
    roomId: roomId,
    question: question,
    options: options ?? this.options,
    status: status ?? this.status,
    createdAt: createdAt,
    eligible: eligible,
    timer: clearTimer ? null : (timer ?? this.timer),
    reportedTotal: reportedTotal ?? this.reportedTotal,
    kind: kind,
    average: average ?? this.average,
    words: words ?? this.words,
    queuePosition: queuePosition,
  );
}

/// Voting window for a poll.
///
/// The timer is stored as an absolute end instant on the *server* clock
/// ([endsAt]) rather than as a counter, so refreshes, reconnects and several
/// devices all derive the same remaining time. While paused, the frozen
/// remaining time is held in [pausedRemainingMs] and [endsAt] is ignored.
/// The backend owns expiry and rejects late votes; the client only displays.
class PollTimer {
  const PollTimer({
    required this.durationMs,
    this.endsAt,
    this.pausedRemainingMs,
  });

  /// Starts running now (server time) for [durationMs].
  factory PollTimer.start(int durationMs, DateTime serverNow) => PollTimer(
    durationMs: durationMs,
    endsAt: serverNow.add(Duration(milliseconds: durationMs)),
  );

  final int durationMs;
  final DateTime? endsAt;
  final int? pausedRemainingMs;

  bool get isPaused => pausedRemainingMs != null;

  int remainingMs(DateTime serverNow) {
    if (isPaused) return pausedRemainingMs!;
    final end = endsAt;
    if (end == null) return durationMs;
    final left = end.difference(serverNow).inMilliseconds;
    return left.clamp(0, durationMs);
  }

  bool isExpired(DateTime serverNow) =>
      !isPaused && endsAt != null && remainingMs(serverNow) == 0;

  PollTimer pause(DateTime serverNow) => isPaused || isExpired(serverNow)
      ? this
      : PollTimer(
          durationMs: durationMs,
          pausedRemainingMs: remainingMs(serverNow),
        );

  PollTimer resume(DateTime serverNow) => !isPaused
      ? this
      : PollTimer(
          durationMs: durationMs,
          endsAt: serverNow.add(Duration(milliseconds: pausedRemainingMs!)),
        );
}

enum QuestionStatus { pending, approved, answered, rejected, hidden }

/// A moderated audience question. Only approved or answered questions are
/// visible to other participants; authors always see their own.
class Question {
  const Question({
    required this.id,
    required this.roomId,
    required this.authorId,
    required this.authorNickname,
    required this.text,
    required this.status,
    required this.createdAt,
    this.pinned = false,
    this.upvoterIds = const {},
    this.upvoteCount,
    this.viewerUpvoted,
  });

  final String id;
  final String roomId;
  final String authorId;
  final String authorNickname;
  final String text;
  final QuestionStatus status;
  final DateTime createdAt;
  final bool pinned;

  /// Participant ids. A set, so one person can only ever count once.
  final Set<String> upvoterIds;

  /// Live mode: the server sends a count, never who upvoted.
  final int? upvoteCount;

  /// Live mode: whether the person on this device upvoted it.
  final bool? viewerUpvoted;

  int get upvotes => upvoteCount ?? upvoterIds.length;

  bool upvotedBy(String participantId) =>
      viewerUpvoted ?? upvoterIds.contains(participantId);

  bool get isPublic =>
      status == QuestionStatus.approved || status == QuestionStatus.answered;

  Question copyWith({
    QuestionStatus? status,
    bool? pinned,
    Set<String>? upvoterIds,
  }) => Question(
    id: id,
    roomId: roomId,
    authorId: authorId,
    authorNickname: authorNickname,
    text: text,
    status: status ?? this.status,
    createdAt: createdAt,
    pinned: pinned ?? this.pinned,
    upvoterIds: upvoterIds ?? this.upvoterIds,
    upvoteCount: upvoteCount,
    viewerUpvoted: viewerUpvoted,
  );
}
