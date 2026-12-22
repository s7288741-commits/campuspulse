import 'package:serverpod/serverpod.dart';

import '../common/room_access.dart';
import '../generated/protocol.dart';
import 'csv.dart';

/// Host-only reports built from stored rows: session analytics and the
/// answers export. Nothing here is estimated or taken from a client.
abstract final class ReportService {
  /// Header of the answers export, in column order.
  static const answerColumns = [
    'room_id',
    'room_code',
    'poll_id',
    'poll_number',
    'poll_type',
    'question',
    'participant_nickname',
    'participant_status',
    'response',
    'quiz_points',
    'poll_started_at',
    'answered_at',
  ];

  /// Names used in the export for each kind of poll.
  static String kindName(PollKind kind) => switch (kind) {
    PollKind.choice => 'single_choice',
    PollKind.multiChoice => 'multiple_choice',
    PollKind.rating => 'rating',
    PollKind.wordCloud => 'word_cloud',
    PollKind.quiz => 'quiz',
  };

  /// Started polls of a room, in start order (drafts have no answers).
  static Future<List<Poll>> _startedPolls(Session session, int roomId) =>
      Poll.db.find(
        session,
        where: (t) =>
            t.roomId.equals(roomId) & t.status.notEquals(PollStatus.draft),
        orderByList: (t) => [t.startedAt.asc(), t.id.asc()],
      );

  static Future<RoomAnalytics> analytics(
    Session session,
    String roomCode,
    String hostToken,
  ) async {
    final room = await Access.host(session, roomCode, hostToken);
    final roomId = room.id!;
    final polls = await _startedPolls(session, roomId);

    final answeredRows = await session.db.unsafeQuery(
      'SELECT v."pollId", COUNT(*) AS "n" FROM "vote" AS v '
      'JOIN "poll" AS p ON p."id" = v."pollId" '
      'WHERE p."roomId" = @roomId GROUP BY v."pollId"',
      parameters: QueryParameters.named({'roomId': roomId}),
    );
    final answered = {
      for (final r in answeredRows)
        r.toColumnMap()['pollId'] as int: r.toColumnMap()['n'] as int,
    };

    // Answers per person, over everyone who joined (removed people too).
    final perPersonRows = await session.db.unsafeQuery(
      'SELECT COUNT(v."id") AS "n" FROM "participant" AS pa '
      'LEFT JOIN "vote" AS v ON v."participantId" = pa."id" '
      'WHERE pa."roomId" = @roomId GROUP BY pa."id"',
      parameters: QueryParameters.named({'roomId': roomId}),
    );
    final histogram = List<int>.filled(polls.length + 1, 0);
    for (final r in perPersonRows) {
      final n = r.toColumnMap()['n'] as int;
      // Votes exist only on started polls, so n <= polls.length.
      histogram[n.clamp(0, polls.length)]++;
    }
    final removed = await Participant.db.count(
      session,
      where: (t) => t.roomId.equals(roomId) & t.removedAt.notEquals(null),
    );

    final stats = [
      for (var i = 0; i < polls.length; i++)
        PollAnalytics(
          pollId: polls[i].id!,
          number: i + 1,
          question: polls[i].question,
          kind: polls[i].kind,
          status: polls[i].status,
          eligible: polls[i].eligibleCount,
          answered: answered[polls[i].id] ?? 0,
          startedAt: polls[i].startedAt,
        ),
    ];
    return RoomAnalytics(
      roomId: roomId,
      joined: perPersonRows.length,
      removed: removed,
      answeredAtLeastOne: perPersonRows.length - histogram[0],
      polls: stats,
      totalAnswers: stats.fold(0, (s, p) => s + p.answered),
      answersPerPerson: histogram,
    );
  }

  /// Every answer in the room, one row each, polls in start order.
  static Future<CsvFile> answersCsv(
    Session session,
    String roomCode,
    String hostToken, {
    DateTime? now,
  }) async {
    final room = await Access.host(session, roomCode, hostToken);
    final roomId = room.id!;
    final polls = await _startedPolls(session, roomId);
    final number = {for (var i = 0; i < polls.length; i++) polls[i].id!: i + 1};
    final byId = {for (final p in polls) p.id!: p};

    final rows = await session.db.unsafeQuery(
      'SELECT v."pollId", v."createdAt", v."points", v."text", '
      'pa."nickname", pa."removedAt", o."optionText", '
      '(SELECT string_agg(o2."optionText", \'; \' ORDER BY o2."displayOrder") '
      ' FROM "vote_choice" AS vc '
      ' JOIN "poll_option" AS o2 ON o2."id" = vc."optionId" '
      ' WHERE vc."voteId" = v."id") AS "picked" '
      'FROM "vote" AS v '
      'JOIN "poll" AS p ON p."id" = v."pollId" '
      'JOIN "participant" AS pa ON pa."id" = v."participantId" '
      'LEFT JOIN "poll_option" AS o ON o."id" = v."optionId" '
      'WHERE p."roomId" = @roomId '
      'ORDER BY v."createdAt" ASC, v."id" ASC',
      parameters: QueryParameters.named({'roomId': roomId}),
    );

    final data = <List<Object?>>[];
    for (final r in rows) {
      final c = r.toColumnMap();
      final poll = byId[c['pollId'] as int];
      if (poll == null) continue; // A vote always belongs to a started poll.
      data.add([
        roomId,
        room.roomCode,
        poll.id,
        number[poll.id],
        kindName(poll.kind),
        poll.question,
        c['nickname'] as String,
        c['removedAt'] == null ? 'in_room' : 'removed',
        (c['optionText'] ?? c['picked'] ?? c['text'] ?? '') as String,
        c['points'] as int?,
        poll.startedAt,
        c['createdAt'] as DateTime,
      ]);
    }
    // Polls in start order; inside a poll, answers in time order.
    data.sort((a, b) {
      final byPoll = (a[3] as int).compareTo(b[3] as int);
      return byPoll != 0
          ? byPoll
          : (a[11] as DateTime).compareTo(b[11] as DateTime);
    });

    final d = (now ?? DateTime.now()).toUtc();
    final stamp =
        '${d.year}${'${d.month}'.padLeft(2, '0')}${'${d.day}'.padLeft(2, '0')}';
    return CsvFile(
      fileName: 'campuspulse_${room.roomCode.toLowerCase()}_answers_$stamp.csv',
      content: Csv.encode([answerColumns, ...data]),
      rows: data.length,
    );
  }
}
