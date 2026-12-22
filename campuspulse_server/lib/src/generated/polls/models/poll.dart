/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;
import '../../polls/models/poll_kind.dart' as _ijpvpx87;
import '../../polls/models/poll_status.dart' as _igde4y22;

/// A poll in a room. Database row (serverOnly); clients receive [PollInfo].
abstract class Poll implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Poll._({
    this.id,
    required this.roomId,
    required this.question,
    _ijpvpx87.PollKind? kind,
    required this.status,
    required this.createdAt,
    this.startedAt,
    this.closedAt,
    this.revealedAt,
    int? eligibleCount,
    int? queuePosition,
    this.timerDurationMs,
    this.timerEndsAt,
    this.timerPausedRemainingMs,
  }) : kind = kind ?? _ijpvpx87.PollKind.choice,
       eligibleCount = eligibleCount ?? 0,
       queuePosition = queuePosition ?? 0;

  factory Poll({
    int? id,
    required int roomId,
    required String question,
    _ijpvpx87.PollKind? kind,
    required _igde4y22.PollStatus status,
    required DateTime createdAt,
    DateTime? startedAt,
    DateTime? closedAt,
    DateTime? revealedAt,
    int? eligibleCount,
    int? queuePosition,
    int? timerDurationMs,
    DateTime? timerEndsAt,
    int? timerPausedRemainingMs,
  }) = _PollImpl;

  factory Poll.fromJson(Map<String, dynamic> jsonSerialization) {
    return Poll(
      id: jsonSerialization['id'] as int?,
      roomId: jsonSerialization['roomId'] as int,
      question: jsonSerialization['question'] as String,
      kind: jsonSerialization['kind'] == null
          ? null
          : _ijpvpx87.PollKind.fromJson((jsonSerialization['kind'] as String)),
      status: _igde4y22.PollStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      startedAt: jsonSerialization['startedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['startedAt']),
      closedAt: jsonSerialization['closedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['closedAt']),
      revealedAt: jsonSerialization['revealedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['revealedAt']),
      eligibleCount: jsonSerialization['eligibleCount'] as int?,
      queuePosition: jsonSerialization['queuePosition'] as int?,
      timerDurationMs: jsonSerialization['timerDurationMs'] as int?,
      timerEndsAt: jsonSerialization['timerEndsAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['timerEndsAt'],
            ),
      timerPausedRemainingMs:
          jsonSerialization['timerPausedRemainingMs'] as int?,
    );
  }

  static final t = PollTable();

  static const db = PollRepository._();

  @override
  int? id;

  /// Owning room. Deleting a room deletes its polls.
  int roomId;

  String question;

  /// What the poll asks for. Polls created before kinds existed are choice.
  _ijpvpx87.PollKind kind;

  _igde4y22.PollStatus status;

  DateTime createdAt;

  DateTime? startedAt;

  /// When voting stopped without a reveal (host or timer).
  DateTime? closedAt;

  DateTime? revealedAt;

  /// Participants in the room when the poll started (for response rate).
  int eligibleCount;

  /// Place among the room's saved drafts, lowest first (ties: oldest
  /// first). Meaningless once the poll has started.
  int queuePosition;

  /// Timer, all null for an untimed poll. Running: endsAt set.
  /// Draft: only timerDurationMs, the time it gets when it starts.
  /// Paused: endsAt null and pausedRemainingMs set.
  int? timerDurationMs;

  DateTime? timerEndsAt;

  int? timerPausedRemainingMs;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Poll]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Poll copyWith({
    int? id,
    int? roomId,
    String? question,
    _ijpvpx87.PollKind? kind,
    _igde4y22.PollStatus? status,
    DateTime? createdAt,
    DateTime? startedAt = const _is.$UndefinedDateTime(),
    DateTime? closedAt = const _is.$UndefinedDateTime(),
    DateTime? revealedAt = const _is.$UndefinedDateTime(),
    int? eligibleCount,
    int? queuePosition,
    int? timerDurationMs,
    DateTime? timerEndsAt = const _is.$UndefinedDateTime(),
    int? timerPausedRemainingMs,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Poll',
      if (id != null) 'id': id,
      'roomId': roomId,
      'question': question,
      'kind': kind.toJson(),
      'status': status.toJson(),
      'createdAt': createdAt.toJson(),
      if (startedAt != null) 'startedAt': startedAt?.toJson(),
      if (closedAt != null) 'closedAt': closedAt?.toJson(),
      if (revealedAt != null) 'revealedAt': revealedAt?.toJson(),
      'eligibleCount': eligibleCount,
      'queuePosition': queuePosition,
      if (timerDurationMs != null) 'timerDurationMs': timerDurationMs,
      if (timerEndsAt != null) 'timerEndsAt': timerEndsAt?.toJson(),
      if (timerPausedRemainingMs != null)
        'timerPausedRemainingMs': timerPausedRemainingMs,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static PollInclude include() {
    return PollInclude._();
  }

  static PollIncludeList includeList({
    _is.WhereExpressionBuilder<PollTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PollTable>? orderBy,
    _is.OrderByListBuilder<PollTable>? orderByList,
    PollInclude? include,
  }) {
    return PollIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Poll.t),
      orderByList: orderByList?.call(Poll.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PollImpl extends Poll {
  _PollImpl({
    int? id,
    required int roomId,
    required String question,
    _ijpvpx87.PollKind? kind,
    required _igde4y22.PollStatus status,
    required DateTime createdAt,
    DateTime? startedAt,
    DateTime? closedAt,
    DateTime? revealedAt,
    int? eligibleCount,
    int? queuePosition,
    int? timerDurationMs,
    DateTime? timerEndsAt,
    int? timerPausedRemainingMs,
  }) : super._(
         id: id,
         roomId: roomId,
         question: question,
         kind: kind,
         status: status,
         createdAt: createdAt,
         startedAt: startedAt,
         closedAt: closedAt,
         revealedAt: revealedAt,
         eligibleCount: eligibleCount,
         queuePosition: queuePosition,
         timerDurationMs: timerDurationMs,
         timerEndsAt: timerEndsAt,
         timerPausedRemainingMs: timerPausedRemainingMs,
       );

  /// Returns a shallow copy of this [Poll]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Poll copyWith({
    Object? id = _Undefined,
    int? roomId,
    String? question,
    _ijpvpx87.PollKind? kind,
    _igde4y22.PollStatus? status,
    DateTime? createdAt,
    DateTime? startedAt = const _is.$UndefinedDateTime(),
    DateTime? closedAt = const _is.$UndefinedDateTime(),
    DateTime? revealedAt = const _is.$UndefinedDateTime(),
    int? eligibleCount,
    int? queuePosition,
    Object? timerDurationMs = _Undefined,
    DateTime? timerEndsAt = const _is.$UndefinedDateTime(),
    Object? timerPausedRemainingMs = _Undefined,
  }) {
    return Poll(
      id: id is int? ? id : this.id,
      roomId: roomId ?? this.roomId,
      question: question ?? this.question,
      kind: kind ?? this.kind,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt is _is.UndefinedSentinel
          ? this.startedAt
          : startedAt,
      closedAt: closedAt is _is.UndefinedSentinel ? this.closedAt : closedAt,
      revealedAt: revealedAt is _is.UndefinedSentinel
          ? this.revealedAt
          : revealedAt,
      eligibleCount: eligibleCount ?? this.eligibleCount,
      queuePosition: queuePosition ?? this.queuePosition,
      timerDurationMs: timerDurationMs is int?
          ? timerDurationMs
          : this.timerDurationMs,
      timerEndsAt: timerEndsAt is _is.UndefinedSentinel
          ? this.timerEndsAt
          : timerEndsAt,
      timerPausedRemainingMs: timerPausedRemainingMs is int?
          ? timerPausedRemainingMs
          : this.timerPausedRemainingMs,
    );
  }
}

class PollUpdateTable extends _is.UpdateTable<PollTable> {
  PollUpdateTable(super.table);

  _is.ColumnValue<int, int> roomId(int value) => _is.ColumnValue(
    table.roomId,
    value,
  );

  _is.ColumnValue<String, String> question(String value) => _is.ColumnValue(
    table.question,
    value,
  );

  _is.ColumnValue<_ijpvpx87.PollKind, _ijpvpx87.PollKind> kind(
    _ijpvpx87.PollKind value,
  ) => _is.ColumnValue(
    table.kind,
    value,
  );

  _is.ColumnValue<_igde4y22.PollStatus, _igde4y22.PollStatus> status(
    _igde4y22.PollStatus value,
  ) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> startedAt(DateTime? value) =>
      _is.ColumnValue(
        table.startedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> closedAt(DateTime? value) =>
      _is.ColumnValue(
        table.closedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> revealedAt(DateTime? value) =>
      _is.ColumnValue(
        table.revealedAt,
        value,
      );

  _is.ColumnValue<int, int> eligibleCount(int value) => _is.ColumnValue(
    table.eligibleCount,
    value,
  );

  _is.ColumnValue<int, int> queuePosition(int value) => _is.ColumnValue(
    table.queuePosition,
    value,
  );

  _is.ColumnValue<int, int> timerDurationMs(int? value) => _is.ColumnValue(
    table.timerDurationMs,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> timerEndsAt(DateTime? value) =>
      _is.ColumnValue(
        table.timerEndsAt,
        value,
      );

  _is.ColumnValue<int, int> timerPausedRemainingMs(int? value) =>
      _is.ColumnValue(
        table.timerPausedRemainingMs,
        value,
      );
}

class PollTable extends _is.Table<int?> {
  PollTable({super.tableRelation}) : super(tableName: 'poll') {
    updateTable = PollUpdateTable(this);
    roomId = _is.ColumnInt(
      'roomId',
      this,
    );
    question = _is.ColumnString(
      'question',
      this,
    );
    kind = _is.ColumnEnum(
      'kind',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    status = _is.ColumnEnum(
      'status',
      this,
      _is.EnumSerialization.byName,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
    startedAt = _is.ColumnDateTime(
      'startedAt',
      this,
    );
    closedAt = _is.ColumnDateTime(
      'closedAt',
      this,
    );
    revealedAt = _is.ColumnDateTime(
      'revealedAt',
      this,
    );
    eligibleCount = _is.ColumnInt(
      'eligibleCount',
      this,
      hasDefault: true,
    );
    queuePosition = _is.ColumnInt(
      'queuePosition',
      this,
      hasDefault: true,
    );
    timerDurationMs = _is.ColumnInt(
      'timerDurationMs',
      this,
    );
    timerEndsAt = _is.ColumnDateTime(
      'timerEndsAt',
      this,
    );
    timerPausedRemainingMs = _is.ColumnInt(
      'timerPausedRemainingMs',
      this,
    );
  }

  late final PollUpdateTable updateTable;

  /// Owning room. Deleting a room deletes its polls.
  late final _is.ColumnInt roomId;

  late final _is.ColumnString question;

  /// What the poll asks for. Polls created before kinds existed are choice.
  late final _is.ColumnEnum<_ijpvpx87.PollKind> kind;

  late final _is.ColumnEnum<_igde4y22.PollStatus> status;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime startedAt;

  /// When voting stopped without a reveal (host or timer).
  late final _is.ColumnDateTime closedAt;

  late final _is.ColumnDateTime revealedAt;

  /// Participants in the room when the poll started (for response rate).
  late final _is.ColumnInt eligibleCount;

  /// Place among the room's saved drafts, lowest first (ties: oldest
  /// first). Meaningless once the poll has started.
  late final _is.ColumnInt queuePosition;

  /// Timer, all null for an untimed poll. Running: endsAt set.
  /// Draft: only timerDurationMs, the time it gets when it starts.
  /// Paused: endsAt null and pausedRemainingMs set.
  late final _is.ColumnInt timerDurationMs;

  late final _is.ColumnDateTime timerEndsAt;

  late final _is.ColumnInt timerPausedRemainingMs;

  @override
  List<_is.Column> get columns => [
    id,
    roomId,
    question,
    kind,
    status,
    createdAt,
    startedAt,
    closedAt,
    revealedAt,
    eligibleCount,
    queuePosition,
    timerDurationMs,
    timerEndsAt,
    timerPausedRemainingMs,
  ];
}

class PollInclude extends _is.IncludeObject {
  PollInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Poll.t;
}

class PollIncludeList extends _is.IncludeList {
  PollIncludeList._({
    _is.WhereExpressionBuilder<PollTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Poll.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Poll.t;
}

class PollRepository {
  const PollRepository._();

  /// Returns a list of [Poll]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<Poll>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PollTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PollTable>? orderBy,
    _is.OrderByListBuilder<PollTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Poll>(
      where: where?.call(Poll.t),
      orderBy: orderBy?.call(Poll.t),
      orderByList: orderByList?.call(Poll.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Poll]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `Poll.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<Poll>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PollTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PollTable>? orderBy,
    _is.OrderByListBuilder<PollTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Poll>(
      where: where?.call(Poll.t),
      orderBy: orderBy?.call(Poll.t),
      orderByList: orderByList?.call(Poll.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Poll] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<Poll?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PollTable>? where,
    int? offset,
    _is.OrderByBuilder<PollTable>? orderBy,
    _is.OrderByListBuilder<PollTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Poll>(
      where: where?.call(Poll.t),
      orderBy: orderBy?.call(Poll.t),
      orderByList: orderByList?.call(Poll.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Poll] by its [id] or null if no such row exists.
  Future<Poll?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Poll>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Poll]s in the list and returns the inserted rows.
  ///
  /// The returned [Poll]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Poll>> insert(
    _is.DatabaseSession session,
    List<Poll> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Poll>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Poll] and returns the inserted row.
  ///
  /// The returned [Poll] will have its `id` field set.
  Future<Poll> insertRow(
    _is.DatabaseSession session,
    Poll row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Poll>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Poll]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [Poll]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Poll>> upsert(
    _is.DatabaseSession session,
    List<Poll> rows, {
    required _is.ColumnSelections<PollTable> conflictColumns,
    _is.ColumnSelections<PollTable>? updateColumns,
    _is.WhereExpressionBuilder<PollTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Poll>(
      rows,
      conflictColumns: conflictColumns(Poll.t),
      updateColumns: updateColumns?.call(Poll.t),
      updateWhere: updateWhere?.call(Poll.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Poll] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [Poll] will have its `id` field set.
  Future<Poll?> upsertRow(
    _is.DatabaseSession session,
    Poll row, {
    required _is.ColumnSelections<PollTable> conflictColumns,
    _is.ColumnSelections<PollTable>? updateColumns,
    _is.WhereExpressionBuilder<PollTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Poll>(
      row,
      conflictColumns: conflictColumns(Poll.t),
      updateColumns: updateColumns?.call(Poll.t),
      updateWhere: updateWhere?.call(Poll.t),
      transaction: transaction,
    );
  }

  /// Updates all [Poll]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Poll>> update(
    _is.DatabaseSession session,
    List<Poll> rows, {
    _is.ColumnSelections<PollTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Poll>(
      rows,
      columns: columns?.call(Poll.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Poll]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Poll> updateRow(
    _is.DatabaseSession session,
    Poll row, {
    _is.ColumnSelections<PollTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Poll>(
      row,
      columns: columns?.call(Poll.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Poll] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Poll?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PollUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Poll>(
      id,
      columnValues: columnValues(Poll.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Poll]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Poll>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PollUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<PollTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PollTable>? orderBy,
    _is.OrderByListBuilder<PollTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Poll>(
      columnValues: columnValues(Poll.t.updateTable),
      where: where(Poll.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Poll.t),
      orderByList: orderByList?.call(Poll.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Poll]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Poll>> delete(
    _is.DatabaseSession session,
    List<Poll> rows, {
    _is.OrderByBuilder<PollTable>? orderBy,
    _is.OrderByListBuilder<PollTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Poll>(
      rows,
      orderBy: orderBy?.call(Poll.t),
      orderByList: orderByList?.call(Poll.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Poll].
  Future<Poll> deleteRow(
    _is.DatabaseSession session,
    Poll row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Poll>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Poll>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PollTable> where,
    _is.OrderByBuilder<PollTable>? orderBy,
    _is.OrderByListBuilder<PollTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Poll>(
      where: where(Poll.t),
      orderBy: orderBy?.call(Poll.t),
      orderByList: orderByList?.call(Poll.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PollTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Poll>(
      where: where?.call(Poll.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Poll] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PollTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Poll>(
      where: where(Poll.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
