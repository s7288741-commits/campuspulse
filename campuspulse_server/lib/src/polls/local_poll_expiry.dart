import 'dart:async';

import 'package:serverpod/serverpod.dart';

/// The in-process stand-in for `PollExpiryCall`.
///
/// A poll timer's end is normally a Serverpod future call, which is stored
/// in PostgreSQL and survives restarts. Some hosts do not run future calls:
/// on Serverpod Cloud's Starter plan, scheduling one throws. Votes and views
/// never depend on the call (each checks the end time itself), but devices
/// learn "time's up" from the `pollClosed` event the close sends. So when
/// scheduling fails, the server keeps a plain timer for the end time here.
///
/// Limits, by design: the timer lives in this process only, so it is lost
/// if the server restarts and fires only on this server copy (Starter runs
/// a single copy). A stale or repeated run is harmless: the close re-reads
/// the poll row under a lock and does nothing unless its time is up.
abstract final class LocalPollExpiry {
  static final Map<int, Timer> _timers = {};

  /// Test hook: makes scheduling behave as on a host without future calls.
  /// Never set outside tests.
  static bool simulateNoFutureCalls = false;

  /// Polls that currently have an in-process timer (for tests).
  static Set<int> get armedPollIds => _timers.keys.toSet();

  /// Runs [close] for [pollId] at [endsAt] (at once if it has passed) in a
  /// fresh session. Replaces any timer the poll already had.
  static void arm(
    Serverpod pod,
    int pollId,
    DateTime endsAt,
    Future<void> Function(Session session, int pollId) close,
  ) {
    cancel(pollId);
    var delay = endsAt.difference(DateTime.now().toUtc());
    if (delay.isNegative) delay = Duration.zero;
    late final Timer timer;
    timer = Timer(delay, () async {
      if (identical(_timers[pollId], timer)) _timers.remove(pollId);
      final session = await pod.createSession(enableLogging: false);
      try {
        await close(session, pollId);
      } catch (e, stackTrace) {
        session.log(
          'Could not close poll $pollId at its timer end.',
          level: LogLevel.error,
          exception: e,
          stackTrace: stackTrace,
        );
      } finally {
        await session.close();
      }
    });
    _timers[pollId] = timer;
  }

  /// Drops the poll's in-process timer, if it has one.
  static void cancel(int pollId) => _timers.remove(pollId)?.cancel();

  /// Drops every in-process timer (for tests).
  static void cancelAll() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
  }
}
