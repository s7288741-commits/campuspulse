// Load test: one host and N participants, each with its own client and
// live connection, as N phones would have. Every number printed is
// measured; every result is checked against what was sent.
//
//   dart run tool/load_test.dart <server url> [participants=50]
//
// It creates one room on the target server and ends it when done.

import 'dart:async';
import 'dart:io';

import 'package:campuspulse_client/campuspulse_client.dart';

final _sw = Stopwatch()..start();
int get _ms => _sw.elapsedMilliseconds;

String _stats(String what, List<int> ms) {
  if (ms.isEmpty) return '$what: none';
  final s = [...ms]..sort();
  int p(double q) => s[((s.length - 1) * q).round()];
  return '$what: n=${s.length} median=${p(.5)}ms p95=${p(.95)}ms '
      'max=${s.last}ms';
}

var _failures = 0;
void check(bool ok, String what) {
  stdout.writeln('${ok ? 'PASS' : 'FAIL'} $what');
  if (!ok) _failures++;
}

class Person {
  Person(this.index, String url) : client = Client(url);
  final int index;
  final Client client;
  late String token;
  final events = <RoomEvent>[];
  final seenAt = <String, int>{};
  StreamSubscription<RoomEvent>? sub;
  String get name => 'Student ${index + 1}';

  void listen(String code) {
    sub = client.room.streamRoom(code, token).listen(
      (e) {
        events.add(e);
        final key = '${e.type.name}:${e.pollId ?? e.poll?.pollId ?? ''}';
        seenAt.putIfAbsent(key, () => _ms);
      },
      onError: (Object e) => stdout.writeln('stream error ($name): $e'),
    );
  }

  Future<int> waitFor(String key, int since, {int timeoutMs = 20000}) async {
    final end = _ms + timeoutMs;
    while (!seenAt.containsKey(key)) {
      if (_ms > end) return -1;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    return seenAt[key]! - since;
  }
}

Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln('usage: dart run tool/load_test.dart <url> [n]');
    exit(64);
  }
  final url = args[0].endsWith('/') ? args[0] : '${args[0]}/';
  final n = args.length > 1 ? int.parse(args[1]) : 50;
  stdout.writeln('Target $url with $n participants');

  final host = Client(url);
  final created = await host.room.createRoom('Load test $n');
  final code = created.state.room.roomCode;
  final hostToken = created.hostToken;
  stdout.writeln('Room $code');

  // ---- Everyone joins at once ------------------------------------------
  final people = [for (var i = 0; i < n; i++) Person(i, url)];
  final joinMs = <int>[];
  final joinErrors = <String>[];
  await Future.wait([
    for (final p in people)
      () async {
        final t = _ms;
        try {
          final r = await p.client.room.joinRoom(code, p.name);
          p.token = r.participantToken;
          joinMs.add(_ms - t);
        } catch (e) {
          joinErrors.add('${p.name}: $e');
        }
      }(),
  ]);
  stdout.writeln(_stats('join', joinMs));
  check(
    joinErrors.isEmpty && joinMs.length == n,
    '$n of $n joined at once '
    '(errors: ${joinErrors.take(3).join('; ')})',
  );

  // ---- Everyone opens the live connection ------------------------------
  final t0 = _ms;
  for (final p in people) {
    p.listen(code);
  }
  final snap = await Future.wait([
    for (final p in people) p.waitFor('snapshot:', t0),
  ]);
  stdout.writeln(
    _stats('live connection snapshot', snap.where((x) => x >= 0).toList()),
  );
  check(snap.every((x) => x >= 0), '$n of $n live connections opened');
  final state = await host.room.getRoomState(code, hostToken);
  check(
    state.participants.length == n,
    'server counts ${state.participants.length} participants',
  );

  Future<void> round(
    String label,
    Future<PollInfo> Function() launch,
    Future<void> Function(Person p, PollInfo poll) answer,
    void Function(PollResults r) verify,
  ) async {
    stdout.writeln('\n-- $label');
    final t = _ms;
    final poll = await launch();
    final reach = await Future.wait([
      for (final p in people) p.waitFor('pollStarted:${poll.pollId}', t),
    ]);
    stdout.writeln(
      _stats('poll reached phones', reach.where((x) => x >= 0).toList()),
    );
    check(reach.every((x) => x >= 0), 'the poll reached all $n phones');

    final voteMs = <int>[];
    final voteErrors = <String>[];
    await Future.wait([
      for (final p in people)
        () async {
          final s = _ms;
          try {
            await answer(p, poll);
            voteMs.add(_ms - s);
          } catch (e) {
            voteErrors.add('${p.name}: $e');
          }
        }(),
    ]);
    stdout.writeln(_stats('answer accepted', voteMs));
    check(
      voteErrors.isEmpty,
      '$n of $n answers accepted at once '
      '(errors: ${voteErrors.take(3).join('; ')})',
    );

    // Timed from the host's tap: phones often hear it before the host's
    // own call returns.
    final tr = _ms;
    final r = await host.poll.revealResults(code, hostToken, poll.pollId);
    check(r.totalVotes == n, 'server stored ${r.totalVotes} answers');
    verify(r);
    final shown = await Future.wait([
      for (final p in people) p.waitFor('resultsRevealed:${poll.pollId}', tr),
    ]);
    stdout.writeln(
      _stats('results reached phones', shown.where((x) => x >= 0).toList()),
    );
    check(shown.every((x) => x >= 0), 'the results reached all $n phones');
    final same = people.where((p) {
      final e = p.events.lastWhere(
        (e) =>
            e.type == RoomEventType.resultsRevealed &&
            e.poll?.pollId == poll.pollId,
        orElse: () => RoomEvent(type: RoomEventType.snapshot, roomId: 0),
      );
      return e.results?.totalVotes == n &&
          e.results!.options.map((o) => o.votes).join(',') ==
              r.options.map((o) => o.votes).join(',');
    }).length;
    check(same == n, '$same of $n phones show exactly the server\'s counts');
  }

  // Single choice: person i picks option i % 3.
  await round(
    'Single choice',
    () => host.poll.launchPoll(code, hostToken, 'Best snack?', [
      'Chips',
      'Fruit',
      'Nuts',
    ]),
    (p, poll) => p.client.poll.submitVote(
      code,
      p.token,
      poll.pollId,
      poll.options[p.index % 3].optionId,
    ),
    (r) {
      final want = [
        for (var k = 0; k < 3; k++)
          [for (var i = 0; i < n; i++) i % 3].where((x) => x == k).length,
      ];
      check(
        [for (final o in r.options) o.votes].toString() == want.toString(),
        'counts ${[for (final o in r.options) o.votes]} == sent $want',
      );
    },
  );

  // Quiz: even-numbered people answer right.
  await round(
    'Quiz',
    () => host.poll.launchPoll(
      code,
      hostToken,
      '2 + 2?',
      ['4', '5'],
      kind: PollKind.quiz,
      correctOption: 0,
    ),
    (p, poll) => p.client.poll.submitVote(
      code,
      p.token,
      poll.pollId,
      poll.options[p.index.isEven ? 0 : 1].optionId,
    ),
    (r) {
      final right = (n + 1) ~/ 2;
      check(
        r.options[0].votes == right && r.options[1].votes == n - right,
        'quiz counts ${r.options[0].votes}/${r.options[1].votes} == sent $right/${n - right}',
      );
    },
  );

  // Word cloud: two words, alternating.
  await round(
    'Word cloud',
    () => host.poll.launchPoll(
      code,
      hostToken,
      'One word?',
      [],
      kind: PollKind.wordCloud,
    ),
    (p, poll) => p.client.poll.submitText(
      code,
      p.token,
      poll.pollId,
      p.index.isEven ? 'Pizza' : 'tacos',
    ),
    (r) {
      final words = {
        for (final w in r.words ?? const <WordCount>[]) w.word: w.count,
      };
      check(
        words['pizza'] == (n + 1) ~/ 2 && words['tacos'] == n ~/ 2,
        'words $words == sent pizza ${(n + 1) ~/ 2}, tacos ${n ~/ 2}',
      );
    },
  );

  // ---- Server-side figures ----------------------------------------------
  stdout.writeln('\n-- Totals from the server');
  final board = await host.quiz.getLeaderboard(code, hostToken);
  final winners = board.entries.where((e) => e.points == 1).length;
  check(
    board.entries.length == n && winners == (n + 1) ~/ 2,
    'leaderboard: ${board.entries.length} people, $winners with a point',
  );
  final a = await host.report.getAnalytics(code, hostToken);
  check(
    a.joined == n && a.answeredAtLeastOne == n && a.totalAnswers == 3 * n,
    'analytics: joined ${a.joined}, answered ${a.answeredAtLeastOne}, '
    'answers ${a.totalAnswers}',
  );
  final csv = await host.report.exportAnswersCsv(code, hostToken);
  check(csv.rows == 3 * n, 'CSV export: ${csv.rows} rows');

  await host.room.endRoom(code, hostToken);
  for (final p in people) {
    await p.sub?.cancel();
    p.client.close();
  }
  host.close();
  stdout.writeln(
    '\n${_failures == 0 ? 'ALL PASSED' : '$_failures FAILED'} '
    'in ${(_ms / 1000).toStringAsFixed(1)} s',
  );
  exit(_failures == 0 ? 0 : 1);
}
