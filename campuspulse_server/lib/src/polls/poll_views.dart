import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'poll_timing.dart';

/// Reads polls of a room from PostgreSQL and turns them into public views.
abstract final class PollViews {
  /// All polls of [roomId], oldest first, each with options in display order.
  /// Two queries in total, regardless of the number of polls.
  static Future<List<PollInfo>> forRoom(
    Session session,
    int roomId, {
    Transaction? transaction,
  }) async {
    final polls = await Poll.db.find(
      session,
      where: (t) => t.roomId.equals(roomId),
      orderBy: (t) => t.id,
      transaction: transaction,
    );
    if (polls.isEmpty) return [];

    final options = await PollOption.db.find(
      session,
      where: (t) => t.pollId.inSet({for (final p in polls) p.id!}),
      orderByList: (t) => [t.pollId, t.displayOrder],
      transaction: transaction,
    );
    final byPoll = <int, List<PollOption>>{};
    for (final o in options) {
      byPoll.putIfAbsent(o.pollId, () => []).add(o);
    }
    return [for (final p in polls) toInfo(p, byPoll[p.id!] ?? const [])];
  }

  /// One poll with its options, or null if it does not exist.
  static Future<PollInfo?> byId(Session session, int pollId) async {
    final poll = await Poll.db.findById(session, pollId);
    if (poll == null) return null;
    final options = await PollOption.db.find(
      session,
      where: (t) => t.pollId.equals(pollId),
    );
    return toInfo(poll, options);
  }

  /// The poll everyone should see: the active one, else the most recently
  /// started one (closed or revealed), else null. Drafts are never returned.
  static PollInfo? current(List<PollInfo> polls) {
    for (final p in polls) {
      if (p.status == PollStatus.active) return p;
    }
    PollInfo? latest;
    for (final p in polls) {
      if (p.status == PollStatus.draft) continue;
      if (latest == null || !_startOf(p).isBefore(_startOf(latest))) {
        latest = p;
      }
    }
    return latest;
  }

  static DateTime _startOf(PollInfo p) => p.startedAt ?? p.createdAt;

  /// [now] is the server clock: it decides whether a running timer has
  /// already ended (then the poll is shown as closed) and is sent along with
  /// the timer so devices can correct for their own clocks.
  static PollInfo toInfo(
    Poll poll,
    List<PollOption> options, {
    DateTime? now,
  }) {
    final at = now ?? DateTime.now().toUtc();
    final expired = PollTiming.isExpired(poll, at);
    final sorted = [...options]
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    // The right answer of a quiz goes out only once it is revealed: before
    // that, no view of the poll (host's included) carries it.
    final showAnswer =
        poll.kind == PollKind.quiz && poll.status == PollStatus.revealed;
    return PollInfo(
      pollId: poll.id!,
      question: poll.question,
      kind: poll.kind,
      status: PollTiming.effectiveStatus(poll, at),
      options: [
        for (final o in sorted)
          PollOptionInfo(
            optionId: o.id!,
            optionText: o.optionText,
            displayOrder: o.displayOrder,
            isCorrect: showAnswer ? o.isCorrect : null,
          ),
      ],
      createdAt: poll.createdAt,
      startedAt: poll.startedAt,
      closedAt: expired ? poll.timerEndsAt : poll.closedAt,
      revealedAt: poll.revealedAt,
      eligibleCount: poll.eligibleCount,
      queuePosition: poll.queuePosition,
      timer: PollTiming.info(poll, at),
    );
  }
}
