import '../common/errors.dart';
import '../generated/protocol.dart';

/// Timer rules for polls. Pure functions of a poll row and "now" (server
/// clock), so they are easy to test and every path uses the same rules.
abstract final class PollTiming {
  static const minSeconds = 10;
  static const maxSeconds = 3600;

  /// Null means untimed. Otherwise 10-3600 seconds, as milliseconds.
  static int? durationMs(int? seconds) {
    if (seconds == null) return null;
    if (seconds < minSeconds || seconds > maxSeconds) {
      throw cpError(
        CampusPulseErrorCode.invalidInput,
        'A poll timer must be between $minSeconds seconds and 60 minutes.',
      );
    }
    return seconds * 1000;
  }

  static bool hasTimer(Poll p) => p.timerDurationMs != null;

  static bool isPaused(Poll p) => p.timerPausedRemainingMs != null;

  /// Active, timer running, and its end time has been reached. Such a poll
  /// accepts no votes even before the scheduled close has written `closed`.
  static bool isExpired(Poll p, DateTime now) =>
      p.status == PollStatus.active &&
      p.timerEndsAt != null &&
      !now.isBefore(p.timerEndsAt!);

  /// What clients are shown: an expired active poll is already `closed`.
  static PollStatus effectiveStatus(Poll p, DateTime now) =>
      isExpired(p, now) ? PollStatus.closed : p.status;

  /// The row closed because its time ran out. `closedAt` is the moment the
  /// timer ended, not the moment the server noticed.
  static Poll closeExpired(Poll p) => p.copyWith(
    status: PollStatus.closed,
    closedAt: p.timerEndsAt,
  );

  static Poll start(Poll p, int durationMs, DateTime now) => p.copyWith(
    timerDurationMs: durationMs,
    timerEndsAt: now.add(Duration(milliseconds: durationMs)),
    timerPausedRemainingMs: null,
  );

  static Poll pause(Poll p, DateTime now) => p.copyWith(
    timerPausedRemainingMs: p.timerEndsAt!
        .difference(now)
        .inMilliseconds
        .clamp(0, p.timerDurationMs!),
    timerEndsAt: null,
  );

  static Poll resume(Poll p, DateTime now) => p.copyWith(
    timerEndsAt: now.add(Duration(milliseconds: p.timerPausedRemainingMs!)),
    timerPausedRemainingMs: null,
  );

  static PollTimerInfo? info(Poll p, DateTime now) => hasTimer(p)
      ? PollTimerInfo(
          durationMs: p.timerDurationMs!,
          endsAt: p.timerEndsAt,
          pausedRemainingMs: p.timerPausedRemainingMs,
          serverNow: now,
        )
      : null;
}
