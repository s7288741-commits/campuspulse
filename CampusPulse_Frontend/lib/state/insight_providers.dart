import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models.dart';
import '../domain/analytics.dart';
import '../domain/engagement.dart';
import 'qa_providers.dart';
import 'session_providers.dart';

/// Leaderboard key: a room and, optionally, a single poll.
typedef BoardKey = ({String roomId, String? pollId});

/// Ranking for a room, or for one poll. Computed from local state with the
/// published rules in [EngagementRules]. The backend computes the real one.
final leaderboardProvider = Provider.family<List<LeaderboardEntry>, BoardKey>((
  ref,
  key,
) {
  return computeLeaderboard(
    participants: ref.watch(participantsForRoomProvider(key.roomId)),
    polls: [
      for (final p in ref.watch(pollsProvider))
        if (p.roomId == key.roomId) p,
    ],
    ballots: ref.watch(ballotsProvider),
    questions: ref.watch(roomQuestionsProvider(key.roomId)),
    pollId: key.pollId,
  );
});

/// Session analytics for a room.
final sessionAnalyticsProvider = Provider.family<SessionAnalytics, String>((
  ref,
  roomId,
) {
  return computeAnalytics(
    participants: ref.watch(participantsForRoomProvider(roomId)),
    polls: [
      for (final p in ref.watch(pollsProvider))
        if (p.roomId == roomId) p,
    ],
    ballots: ref.watch(ballotsProvider),
  );
});

/// The poll a per-poll view should default to: the live one, else the latest.
final focusPollProvider = Provider.family<Poll?, String>((ref, roomId) {
  Poll? latest;
  for (final p in ref.watch(pollsProvider)) {
    if (p.roomId != roomId || p.status == PollStatus.draft) continue;
    if (p.status == PollStatus.live) return p;
    if (latest == null || p.createdAt.isAfter(latest.createdAt)) latest = p;
  }
  return latest;
});
