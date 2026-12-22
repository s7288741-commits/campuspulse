import 'dart:collection';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'errors.dart';
import 'tokens.dart';

/// How many calls of one kind a caller may make within [window].
class RateRule {
  const RateRule(this.name, this.limit, this.window);
  final String name;
  final int limit;
  final Duration window;
}

/// The published limits. Generous for a real class (a whole lecture hall
/// can share one campus Wi-Fi address), tight enough to stop a script.
abstract final class Limits {
  /// Rooms created from one network address.
  static const createRoom = RateRule('create', 10, Duration(minutes: 10));

  /// Room previews and joins from one network address. The app makes two
  /// calls per person (preview, then join), so this lets about 600 people
  /// a minute in through one campus Wi-Fi address, across all its rooms.
  static const joinRoom = RateRule('join', 1200, Duration(minutes: 1));

  /// Votes and text answers per participant credential.
  static const answer = RateRule('answer', 30, Duration(minutes: 1));

  /// Questions and upvotes per participant credential.
  static const question = RateRule('question', 20, Duration(minutes: 1));

  /// Host actions (polls, lock, remove, moderation) per host credential.
  static const host = RateRule('host', 240, Duration(minutes: 1));

  /// Reads (room state, results, leaderboard) per credential.
  static const read = RateRule('read', 240, Duration(minutes: 1));

  /// Analytics and CSV exports per host credential.
  static const report = RateRule('report', 120, Duration(minutes: 1));

  /// Every call from one network address, whatever it is.
  static const perAddress = RateRule('address', 3000, Duration(minutes: 1));
}

/// Sliding-window counter kept in this server's memory.
///
/// Limits apply per server instance: with several instances behind a load
/// balancer a caller can reach at most limit × instances.
class RateLimiter {
  RateLimiter({DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  final DateTime Function() _now;
  final Map<String, ListQueue<DateTime>> _hits = {};

  /// Counts one call for [key] under [rule]. Returns null when allowed,
  /// otherwise how long until the next call is allowed (nothing counted).
  Duration? hit(RateRule rule, String key) {
    final now = _now();
    final id = '${rule.name}:$key';
    final q = _hits.putIfAbsent(id, ListQueue.new);
    final start = now.subtract(rule.window);
    while (q.isNotEmpty && !q.first.isAfter(start)) {
      q.removeFirst();
    }
    if (q.length >= rule.limit) return q.first.add(rule.window).difference(now);
    q.addLast(now);
    if (_hits.length > 50000) _prune(now);
    return null;
  }

  /// Drops keys with no call in the longest window, so memory stays bounded.
  void _prune(DateTime now) {
    final cutoff = now.subtract(const Duration(minutes: 10));
    _hits.removeWhere((_, q) => q.isEmpty || !q.last.isAfter(cutoff));
  }

  int get trackedKeys => _hits.length;
}

/// Entry point used by every endpoint method.
abstract final class RateLimit {
  static RateLimiter limiter = RateLimiter();

  /// The caller's network address, or null for calls with no HTTP request
  /// (internal calls and the test harness), which skip address limits.
  ///
  /// Behind a reverse proxy (Serverpod Cloud) the socket address is the
  /// proxy's, so the address the proxy appended last to X-Forwarded-For is
  /// used: earlier entries are written by the client and can be forged.
  static String? Function(Session session) addressOf = _address;

  /// How many trusted proxies in front of the server each append one
  /// entry to X-Forwarded-For. The client's address is the entry that many
  /// places from the end; anything before it was written by the client.
  static int proxyHops = 1;

  static int _logged = 0;

  static String? _address(Session session) {
    final request = session.request;
    if (request == null) return null;
    final header = request.headers['x-forwarded-for'];
    final entries = [
      for (final line in header ?? const <String>[])
        for (final part in line.split(','))
          if (part.trim().isNotEmpty) part.trim(),
    ];
    if (_logged < 3) {
      // Shape only, never an address: confirms [proxyHops] on a new host.
      _logged++;
      session.log('X-Forwarded-For has ${entries.length} entries');
    }
    if (proxyHops > 0 && entries.length >= proxyHops) {
      return entries[entries.length - proxyHops];
    }
    return request.connectionInfo.remote.address.toString();
  }

  /// Limits a call keyed by the caller's network address.
  static void byAddress(Session session, RateRule rule) {
    final address = addressOf(session);
    if (address == null) return;
    _check(rule, address);
    _check(Limits.perAddress, address);
  }

  /// Limits a call keyed by the credential it carries (only its hash is
  /// kept in memory), plus the overall address limit.
  static void byToken(Session session, RateRule rule, String token) {
    _check(rule, Tokens.hash(token));
    final address = addressOf(session);
    if (address != null) _check(Limits.perAddress, address);
  }

  static void _check(RateRule rule, String key) {
    final wait = limiter.hit(rule, key);
    if (wait == null) return;
    final seconds = (wait.inMilliseconds / 1000).ceil().clamp(1, 3600);
    throw cpError(
      CampusPulseErrorCode.rateLimited,
      'Too many requests. Try again in $seconds seconds.',
    );
  }
}
