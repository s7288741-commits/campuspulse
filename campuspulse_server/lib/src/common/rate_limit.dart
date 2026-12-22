import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:math';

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
  /// proxy's; see [clientAddress] for how the caller is found instead.
  static String? Function(Session session) addressOf = _address;

  static int _logged = 0;

  /// Addresses this server's own hostname resolves to (its front door),
  /// looked up once per Host header. Used only to label the shape log.
  static final Set<String> _ownFront = {};
  static final Set<String> _lookedUp = {};
  static String? _lastCaller;

  /// Random per process, so the log shows how many instances serve calls.
  static final String _instance = [
    for (var i = 0; i < 4; i++)
      'abcdefghijklmnopqrstuvwxyz'[Random().nextInt(26)],
  ].join();

  static String? _address(Session session) {
    final request = session.request;
    if (request == null) return null;
    final header = request.headers['x-forwarded-for'];
    final socket = request.connectionInfo.remote.address.toString();
    final entries = [
      for (final line in header ?? const <String>[])
        for (final part in line.split(','))
          if (part.trim().isNotEmpty) part.trim(),
    ];
    final host = request.url.host;
    if (host.isNotEmpty && _lookedUp.add(host)) {
      unawaited(
        InternetAddress.lookup(host)
            .then((list) => _ownFront.addAll(list.map((a) => a.address)))
            .catchError((Object _) => _lookedUp.remove(host)),
      );
    }
    final picked = clientAddress(entries, socket);
    final sameAsLast = picked == _lastCaller;
    _lastCaller = picked;
    if (_logged < 40 && _lookedUp.isNotEmpty && _ownFront.isNotEmpty) {
      // The header's shape only, never an address: confirms on a new host
      // which entries its proxies add.
      _logged++;
      String label(String e) =>
          _ownFront.contains(e) ? 'own-front' : addressKind(e);
      stdout.writeln(
        'rate-limit address: X-Forwarded-For '
        '[${entries.map(label).join(', ')}], socket ${addressKind(socket)}, '
        'caller entry ${entries.indexOf(picked) + 1} ${label(picked)}, '
        'instance $_instance, same caller as last ${sameAsLast ? 'yes' : 'no'}',
      );
    }
    return picked;
  }

  /// The caller, from the X-Forwarded-For [entries] and the [socket]
  /// address. Each proxy appends the address it received from, so the list
  /// is read from the right: past this platform's private hops and Google
  /// front ends, then past the Google load balancer's own public address
  /// (it appends `caller, its address`). The next entry is the caller.
  /// Entries further left were written by the caller and are never
  /// trusted. With no proxy in front, the socket address is the caller.
  ///
  /// Serverpod Cloud, as logged: [caller, own-front, google-lb, private].
  static String clientAddress(List<String> entries, String socket) {
    if (addressKind(socket) == 'public') return socket;
    var i = entries.length - 1;
    var behindGoogle = false;
    while (i >= 0) {
      final kind = addressKind(entries[i]);
      if (kind == 'google-lb') {
        behindGoogle = true;
      } else if (kind != 'private') {
        break;
      }
      i--;
    }
    // Google's load balancer adds its own address after the caller's.
    if (behindGoogle && i >= 1) i--;
    if (i >= 0 && addressKind(entries[i]) == 'public') return entries[i];
    // Nothing usable (e.g. only private hops in a local setup).
    return entries.isNotEmpty ? entries.first : socket;
  }

  /// 'private' (loopback, private, link-local, unique-local), 'google-lb'
  /// (Google front ends: 35.191.0.0/16, 130.211.0.0/22), 'public', or
  /// 'invalid'.
  static String addressKind(String text) {
    final ip = InternetAddress.tryParse(text.trim());
    if (ip == null) return 'invalid';
    if (ip.isLoopback || ip.isLinkLocal) return 'private';
    final b = ip.rawAddress;
    if (ip.type == InternetAddressType.IPv4) {
      if (b[0] == 10 ||
          (b[0] == 172 && b[1] >= 16 && b[1] <= 31) ||
          (b[0] == 192 && b[1] == 168) ||
          (b[0] == 100 && b[1] >= 64 && b[1] <= 127) ||
          b[0] == 0) {
        return 'private';
      }
      if ((b[0] == 35 && b[1] == 191) ||
          (b[0] == 130 && b[1] == 211 && b[2] < 4)) {
        return 'google-lb';
      }
      return 'public';
    }
    // IPv6: unique-local fc00::/7; IPv4-mapped addresses judged as IPv4.
    if ((b[0] & 0xfe) == 0xfc) return 'private';
    final mapped =
        b.sublist(0, 10).every((x) => x == 0) && b[10] == 0xff && b[11] == 0xff;
    if (mapped) return addressKind(b.sublist(12).join('.'));
    if (b.every((x) => x == 0)) return 'private';
    return 'public';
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
