import '../data/models.dart';

/// The points system. Deterministic and published to participants, so the
/// same inputs always give the same ranking. The backend must compute this
/// authoritatively with identical rules; the client only displays it.
abstract final class EngagementRules {
  /// Once per poll, for the first (and only) answer.
  static const participation = 10;

  /// Answered with the leading option once results are known (ties count).
  static const majority = 5;

  /// Answering consecutive polls: +2 for each poll in a run after the first,
  /// at most +6 per poll.
  static const streakStep = 2;
  static const streakCap = 6;

  /// A question the host approved (or answered). Only the first three count,
  /// so submitting many questions cannot be farmed for points.
  static const question = 5;
  static const questionCap = 3;

  static const summary = [
    '+10 for answering a poll',
    '+5 for choosing the room\u2019s top answer',
    '+2 for each poll in a row, up to +6',
    '+5 for each approved question, up to 3',
  ];
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.participantId,
    required this.nickname,
    required this.rank,
    required this.points,
    required this.pollsAnswered,
    required this.pollsEligible,
    required this.majorityHits,
    required this.streak,
    required this.participationPoints,
    required this.majorityPoints,
    required this.streakPoints,
    required this.questionPoints,
    this.movement = 0,
  });

  final String participantId;
  final String nickname;
  final int rank;
  final int points;
  final int pollsAnswered;
  final int pollsEligible;
  final int majorityHits;

  /// Current run of consecutive polls answered.
  final int streak;
  final int participationPoints;
  final int majorityPoints;
  final int streakPoints;
  final int questionPoints;

  /// Places gained (+) or lost (-) since the previous poll. 0 when unchanged
  /// or when there is nothing earlier to compare with.
  final int movement;

  double get participationRate =>
      pollsEligible == 0 ? 0 : pollsAnswered / pollsEligible;
}

typedef Ballots = Map<String, Map<String, String>>;

/// Builds the ranking for one room.
///
/// [pollId] limits the ranking to a single poll (no streaks, no questions).
/// A participant only counts for polls launched after they joined, or polls
/// they answered. Votes are one per participant per poll by construction.
List<LeaderboardEntry> computeLeaderboard({
  required List<Participant> participants,
  required List<Poll> polls,
  required Ballots ballots,
  List<Question> questions = const [],
  String? pollId,
}) {
  final ordered = [
    for (final p in polls)
      if (p.status != PollStatus.draft) p,
  ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  final scoped = pollId == null
      ? ordered
      : [
          for (final p in ordered)
            if (p.id == pollId) p,
        ];

  var current = _score(
    participants,
    scoped,
    ballots,
    pollId == null ? questions : const [],
    streaks: pollId == null,
  );

  // Movement: compare with the ranking before the most recent poll that
  // received any answers.
  Map<String, int> previous = const {};
  if (pollId == null) {
    final withVotes = [
      for (final p in scoped)
        if ((ballots[p.id] ?? const {}).isNotEmpty) p,
    ];
    if (withVotes.length >= 2) {
      final last = withVotes.last;
      final before = _score(
        participants,
        [
          for (final p in scoped)
            if (p.id != last.id) p,
        ],
        ballots,
        questions,
      );
      previous = {for (final e in before) e.participantId: e.rank};
    }
  }
  current = [
    for (final e in current)
      _withMovement(
        e,
        previous.containsKey(e.participantId)
            ? previous[e.participantId]! - e.rank
            : 0,
      ),
  ];
  return current;
}

LeaderboardEntry _withMovement(LeaderboardEntry e, int movement) =>
    LeaderboardEntry(
      participantId: e.participantId,
      nickname: e.nickname,
      rank: e.rank,
      points: e.points,
      pollsAnswered: e.pollsAnswered,
      pollsEligible: e.pollsEligible,
      majorityHits: e.majorityHits,
      streak: e.streak,
      participationPoints: e.participationPoints,
      majorityPoints: e.majorityPoints,
      streakPoints: e.streakPoints,
      questionPoints: e.questionPoints,
      movement: movement,
    );

List<LeaderboardEntry> _score(
  List<Participant> participants,
  List<Poll> polls,
  Ballots ballots,
  List<Question> questions, {
  bool streaks = true,
}) {
  final rows = <LeaderboardEntry>[];
  for (final person in participants) {
    var eligible = 0;
    var answered = 0;
    var majority = 0;
    var run = 0;
    var partPts = 0;
    var majPts = 0;
    var streakPts = 0;

    for (final poll in polls) {
      final choice = ballots[poll.id]?[person.id];
      final present =
          !person.joinedAt.isAfter(poll.createdAt) || choice != null;
      if (!present) continue;
      eligible++;
      if (choice == null) {
        run = 0;
        continue;
      }
      answered++;
      run++;
      partPts += EngagementRules.participation;
      final resultsKnown = poll.status != PollStatus.live;
      if (resultsKnown && poll.leaders.any((o) => o.id == choice)) {
        majority++;
        majPts += EngagementRules.majority;
      }
      if (streaks && run >= 2) {
        final bonus = (run - 1) * EngagementRules.streakStep;
        streakPts += bonus > EngagementRules.streakCap
            ? EngagementRules.streakCap
            : bonus;
      }
    }

    final countedQuestions = questions
        .where((q) => q.authorId == person.id && q.isPublic)
        .length;
    final qPts =
        (countedQuestions > EngagementRules.questionCap
            ? EngagementRules.questionCap
            : countedQuestions) *
        EngagementRules.question;

    rows.add(
      LeaderboardEntry(
        participantId: person.id,
        nickname: person.nickname,
        rank: 0,
        points: partPts + majPts + streakPts + qPts,
        pollsAnswered: answered,
        pollsEligible: eligible,
        majorityHits: majority,
        streak: run,
        participationPoints: partPts,
        majorityPoints: majPts,
        streakPoints: streakPts,
        questionPoints: qPts,
      ),
    );
  }

  rows.sort((a, b) {
    final byPoints = b.points.compareTo(a.points);
    if (byPoints != 0) return byPoints;
    final byAnswered = b.pollsAnswered.compareTo(a.pollsAnswered);
    if (byAnswered != 0) return byAnswered;
    final byName = a.nickname.toLowerCase().compareTo(b.nickname.toLowerCase());
    return byName != 0 ? byName : a.participantId.compareTo(b.participantId);
  });

  // Standard competition ranking: equal points share a rank (1, 2, 2, 4).
  return [
    for (final r in rows)
      LeaderboardEntry(
        participantId: r.participantId,
        nickname: r.nickname,
        rank: 1 + rows.where((o) => o.points > r.points).length,
        points: r.points,
        pollsAnswered: r.pollsAnswered,
        pollsEligible: r.pollsEligible,
        majorityHits: r.majorityHits,
        streak: r.streak,
        participationPoints: r.participationPoints,
        majorityPoints: r.majorityPoints,
        streakPoints: r.streakPoints,
        questionPoints: r.questionPoints,
      ),
  ];
}
