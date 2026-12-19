import '../data/models.dart';
import 'analytics.dart';

class CsvFile {
  const CsvFile({
    required this.name,
    required this.content,
    required this.rows,
  });

  final String name;
  final String content;

  /// Data rows, not counting the header.
  final int rows;

  bool get isEmpty => rows == 0;
}

/// Plain CSV builders. They only format data they are given.
abstract final class CsvExport {
  /// Escapes one cell. Cells that start with `=`, `+`, `-`, `@`, tab or CR
  /// are prefixed with an apostrophe so spreadsheets never run them as
  /// formulas (CSV injection). Participant-typed text reaches these cells.
  static String cell(Object? value) {
    var t = value?.toString() ?? '';
    if (t.isNotEmpty && '=+-@\t\r'.contains(t[0])) t = "'$t";
    if (t.contains(RegExp(r'[",\n\r]'))) {
      t = '"${t.replaceAll('"', '""')}"';
    }
    return t;
  }

  static String _line(List<Object?> cells) => cells.map(cell).join(',');

  static String _pct(double v) => (v * 100).toStringAsFixed(1);

  static String slug(String v) {
    final s = v
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return s.isEmpty ? 'room' : (s.length > 40 ? s.substring(0, 40) : s);
  }

  static String fileName(String kind, Room room, DateTime date) {
    final d =
        '${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}';
    return 'campuspulse_${slug(room.name)}_${room.code.toLowerCase()}_${kind}_$d.csv';
  }

  /// One row per poll, with the room it belongs to.
  static CsvFile sessionAnalytics(
    Room room,
    SessionAnalytics a,
    DateTime date,
  ) {
    final lines = [
      _line([
        'room_name',
        'room_code',
        'poll_number',
        'question',
        'status',
        'eligible_participants',
        'votes',
        'unanswered',
        'response_rate_percent',
        'top_answer',
        'top_answer_votes',
      ]),
      for (final s in a.pollStats)
        _line([
          room.name,
          room.code,
          s.number,
          s.poll.question,
          s.poll.status.name,
          s.eligible,
          s.votes,
          s.unanswered,
          _pct(s.responseRate),
          s.top?.label ?? '',
          s.top?.votes ?? 0,
        ]),
    ];
    return CsvFile(
      name: fileName('session-analytics', room, date),
      content: lines.join('\r\n'),
      rows: a.pollStats.length,
    );
  }

  /// Headline numbers as metric,value pairs.
  static CsvFile sessionSummary(Room room, SessionAnalytics a, DateTime date) {
    final rows = <List<Object?>>[
      ['room_name', room.name],
      ['room_code', room.code],
      ['total_participants', a.totalParticipants],
      ['participants_who_answered', a.activeParticipants],
      ['total_polls', a.totalPolls],
      ['total_votes', a.totalVotes],
      ['average_response_rate_percent', _pct(a.avgResponseRate)],
      ['engagement_rate_percent', _pct(a.engagementRate)],
    ];
    return CsvFile(
      name: fileName('session-summary', room, date),
      content: [
        _line(['metric', 'value']),
        for (final r in rows) _line(r),
      ].join('\r\n'),
      rows: a.isEmpty ? 0 : rows.length,
    );
  }

  /// One row per answer option per poll.
  static CsvFile pollResults(
    Room room,
    List<PollStat> stats,
    DateTime date, {
    String kind = 'poll-results',
  }) {
    final lines = [
      _line([
        'room_name',
        'room_code',
        'poll_number',
        'question',
        'poll_status',
        'option',
        'option_label',
        'votes',
        'percent_of_votes',
        'total_votes',
      ]),
      for (final s in stats)
        for (var i = 0; i < s.poll.options.length; i++)
          _line([
            room.name,
            room.code,
            s.number,
            s.poll.question,
            s.poll.status.name,
            String.fromCharCode(65 + i),
            s.poll.options[i].label,
            s.poll.options[i].votes,
            _pct(s.poll.share(s.poll.options[i])),
            s.votes,
          ]),
    ];
    return CsvFile(
      name: fileName(kind, room, date),
      content: lines.join('\r\n'),
      rows: stats.fold(0, (n, s) => n + s.poll.options.length),
    );
  }
}
