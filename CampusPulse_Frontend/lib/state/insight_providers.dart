import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';

import '../data/models.dart';
import '../domain/analytics.dart';
import '../domain/engagement.dart';
import 'live_session.dart';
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

/// Live mode: analytics counted by the server. Fetched again when a poll
/// of the room starts, changes status or gets an answer, or someone joins.
final serverAnalyticsProvider = FutureProvider.autoDispose
    .family<SessionAnalytics, String>((ref, roomId) {
      ref.watch(
        pollsProvider.select(
          (polls) => [
            for (final p in polls)
              if (p.roomId == roomId && p.status != PollStatus.draft)
                '${p.id}:${p.status.name}:${p.totalVotes}',
          ].join(','),
        ),
      );
      ref.watch(
        participantsForRoomProvider(roomId).select((list) => list.length),
      );
      // A burst of votes changes the key many times a second; each change
      // restarts this provider, so only the last one, after a short quiet
      // moment, reaches the server (which also rate-limits).
      var cancelled = false;
      ref.onDispose(() => cancelled = true);
      return Future<void>.delayed(const Duration(milliseconds: 600)).then((_) {
        if (cancelled) throw StateError('superseded');
        return ref.read(liveSessionProvider).analytics(roomId);
      });
    });

/// What the analytics and export screens show: the server's numbers in
/// live mode, this device's demo session otherwise.
final roomAnalyticsProvider = Provider.autoDispose
    .family<AsyncValue<SessionAnalytics>, String>((ref, roomId) {
      if (!AppConfig.isLive) {
        return AsyncData(ref.watch(sessionAnalyticsProvider(roomId)));
      }
      return ref.watch(serverAnalyticsProvider(roomId));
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
