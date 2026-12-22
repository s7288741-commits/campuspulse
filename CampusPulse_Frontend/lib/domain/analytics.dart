import '../data/models.dart';
import 'engagement.dart';

class PollStat {
  const PollStat({
    required this.number,
    required this.poll,
    required this.votes,
    required this.eligible,
  });

  /// 1-based position in launch order.
  final int number;
  final Poll poll;
  final int votes;

  /// People who could answer: the headcount at launch, or the votes received
  /// if more people than that answered.
  final int eligible;

  double get responseRate => eligible == 0 ? 0 : votes / eligible;
  int get unanswered => eligible - votes < 0 ? 0 : eligible - votes;
  PollOption? get top => poll.leading;
}

class SessionAnalytics {
  const SessionAnalytics({
    required this.totalParticipants,
    required this.activeParticipants,
    required this.totalPolls,
    required this.totalVotes,
    required this.avgResponseRate,
    required this.engagementRate,
    required this.pollStats,
    required this.answersPerParticipant,
    this.fromServer = false,
  });

  final int totalParticipants;

  /// Participants who answered at least one poll.
  final int activeParticipants;
  final int totalPolls;
  final int totalVotes;

  /// Mean of every poll's response rate.
  final double avgResponseRate;

  /// Share of participants who answered at least one poll.
  final double engagementRate;
  final List<PollStat> pollStats;

  /// Index = number of polls answered (0..totalPolls); value = people.
  final List<int> answersPerParticipant;

  /// True when every number came from the server's stored data (live
  /// mode); false for figures computed on this device (demo mode).
  final bool fromServer;

  bool get isEmpty => totalPolls == 0;
}

/// One started poll as the server counted it.
typedef ServerPollCount = ({Poll poll, int answered, int eligible});

/// Live mode: the server's counts in the shape the screens use. [polls]
/// are in start order. Nothing is computed from this device's ballots,
/// which in live mode only hold this device's own answers.
SessionAnalytics analyticsFromServer({
  required int joined,
  required int answeredAtLeastOne,
  required List<int> answersPerPerson,
  required List<ServerPollCount> polls,
}) {
  final stats = [
    for (var i = 0; i < polls.length; i++)
      PollStat(
        number: i + 1,
        poll: polls[i].poll,
        votes: polls[i].answered,
        // As in [computeAnalytics]: never fewer eligible than answered.
        eligible: polls[i].eligible > polls[i].answered
            ? polls[i].eligible
            : polls[i].answered,
      ),
  ];
  final avg = stats.isEmpty
      ? 0.0
      : stats.fold<double>(0, (s, e) => s + e.responseRate) / stats.length;
  return SessionAnalytics(
    totalParticipants: joined,
    activeParticipants: answeredAtLeastOne,
    totalPolls: stats.length,
    totalVotes: stats.fold(0, (s, e) => s + e.votes),
    avgResponseRate: avg,
    engagementRate: joined == 0 ? 0 : answeredAtLeastOne / joined,
    pollStats: stats,
    answersPerParticipant: answersPerPerson,
    fromServer: true,
  );
}

/// Computed only from the room's own participants, polls and ballots. No
/// value is invented: with no polls everything is zero.
SessionAnalytics computeAnalytics({
  required List<Participant> participants,
  required List<Poll> polls,
  required Ballots ballots,
}) {
  final ordered = [
    for (final p in polls)
      if (p.status != PollStatus.draft) p,
  ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  final stats = [
    for (var i = 0; i < ordered.length; i++)
      PollStat(
        number: i + 1,
        poll: ordered[i],
        votes: ordered[i].totalVotes,
        eligible: ordered[i].eligible > ordered[i].totalVotes
            ? ordered[i].eligible
            : ordered[i].totalVotes,
      ),
  ];

  final counts = List<int>.filled(ordered.length + 1, 0);
  var active = 0;
  for (final person in participants) {
    final answered = ordered
        .where((p) => ballots[p.id]?[person.id] != null)
        .length;
    counts[answered]++;
    if (answered > 0) active++;
  }

  final avg = stats.isEmpty
      ? 0.0
      : stats.fold<double>(0, (s, e) => s + e.responseRate) / stats.length;

  return SessionAnalytics(
    totalParticipants: participants.length,
    activeParticipants: active,
    totalPolls: ordered.length,
    totalVotes: stats.fold(0, (s, e) => s + e.votes),
    avgResponseRate: avg,
    engagementRate: participants.isEmpty ? 0 : active / participants.length,
    pollStats: stats,
    answersPerParticipant: counts,
  );
}
