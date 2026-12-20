import 'package:serverpod/serverpod.dart';

import 'poll_service.dart';

/// Scheduled when a timer starts or resumes, for the moment it ends.
///
/// Serverpod stores scheduled calls in PostgreSQL, so they survive a server
/// restart. A call that is out of date (the timer was paused, resumed or the
/// poll already ended) finds nothing to do: the poll row decides, not the
/// schedule. Votes never depend on this call running on time: each vote
/// checks the end time itself.
class PollExpiryCall extends FutureCall {
  Future<void> closeIfExpired(Session session, int pollId) =>
      PollService.closeIfExpired(session, pollId);
}
