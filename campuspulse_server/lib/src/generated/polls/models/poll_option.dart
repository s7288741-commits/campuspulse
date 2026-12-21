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

/// One answer choice of a poll. Database row (serverOnly); clients receive
/// [PollOptionInfo].
abstract class PollOption
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  PollOption._({
    this.id,
    required this.pollId,
    required this.optionText,
    required this.displayOrder,
    bool? isCorrect,
  }) : isCorrect = isCorrect ?? false;

  factory PollOption({
    int? id,
    required int pollId,
    required String optionText,
    required int displayOrder,
    bool? isCorrect,
  }) = _PollOptionImpl;

  factory PollOption.fromJson(Map<String, dynamic> jsonSerialization) {
    return PollOption(
      id: jsonSerialization['id'] as int?,
      pollId: jsonSerialization['pollId'] as int,
      optionText: jsonSerialization['optionText'] as String,
      displayOrder: jsonSerialization['displayOrder'] as int,
      isCorrect: jsonSerialization['isCorrect'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['isCorrect']),
    );
  }

  static final t = PollOptionTable();

  static const db = PollOptionRepository._();

  @override
  int? id;

  /// Owning poll. Deleting a poll deletes its options.
  int pollId;

  String optionText;

  /// 0-based position, as entered by the host.
  int displayOrder;

  /// Quiz only: the right answer. Never sent to a client before reveal.
  bool isCorrect;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PollOption]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  PollOption copyWith({
    int? id,
    int? pollId,
    String? optionText,
    int? displayOrder,
    bool? isCorrect,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PollOption',
      if (id != null) 'id': id,
      'pollId': pollId,
      'optionText': optionText,
      'displayOrder': displayOrder,
      'isCorrect': isCorrect,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static PollOptionInclude include() {
    return PollOptionInclude._();
  }

  static PollOptionIncludeList includeList({
    _is.WhereExpressionBuilder<PollOptionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PollOptionTable>? orderBy,
    _is.OrderByListBuilder<PollOptionTable>? orderByList,
    PollOptionInclude? include,
  }) {
    return PollOptionIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PollOption.t),
      orderByList: orderByList?.call(PollOption.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PollOptionImpl extends PollOption {
  _PollOptionImpl({
    int? id,
    required int pollId,
    required String optionText,
    required int displayOrder,
    bool? isCorrect,
  }) : super._(
         id: id,
         pollId: pollId,
         optionText: optionText,
         displayOrder: displayOrder,
         isCorrect: isCorrect,
       );

  /// Returns a shallow copy of this [PollOption]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  PollOption copyWith({
    Object? id = _Undefined,
    int? pollId,
    String? optionText,
    int? displayOrder,
    bool? isCorrect,
  }) {
    return PollOption(
      id: id is int? ? id : this.id,
      pollId: pollId ?? this.pollId,
      optionText: optionText ?? this.optionText,
      displayOrder: displayOrder ?? this.displayOrder,
      isCorrect: isCorrect ?? this.isCorrect,
    );
  }
}

class PollOptionUpdateTable extends _is.UpdateTable<PollOptionTable> {
  PollOptionUpdateTable(super.table);

  _is.ColumnValue<int, int> pollId(int value) => _is.ColumnValue(
    table.pollId,
    value,
  );

  _is.ColumnValue<String, String> optionText(String value) => _is.ColumnValue(
    table.optionText,
    value,
  );

  _is.ColumnValue<int, int> displayOrder(int value) => _is.ColumnValue(
    table.displayOrder,
    value,
  );

  _is.ColumnValue<bool, bool> isCorrect(bool value) => _is.ColumnValue(
    table.isCorrect,
    value,
  );
}

class PollOptionTable extends _is.Table<int?> {
  PollOptionTable({super.tableRelation}) : super(tableName: 'poll_option') {
    updateTable = PollOptionUpdateTable(this);
    pollId = _is.ColumnInt(
      'pollId',
      this,
    );
    optionText = _is.ColumnString(
      'optionText',
      this,
    );
    displayOrder = _is.ColumnInt(
      'displayOrder',
      this,
    );
    isCorrect = _is.ColumnBool(
      'isCorrect',
      this,
      hasDefault: true,
    );
  }

  late final PollOptionUpdateTable updateTable;

  /// Owning poll. Deleting a poll deletes its options.
  late final _is.ColumnInt pollId;

  late final _is.ColumnString optionText;

  /// 0-based position, as entered by the host.
  late final _is.ColumnInt displayOrder;

  /// Quiz only: the right answer. Never sent to a client before reveal.
  late final _is.ColumnBool isCorrect;

  @override
  List<_is.Column> get columns => [
    id,
    pollId,
    optionText,
    displayOrder,
    isCorrect,
  ];
}

class PollOptionInclude extends _is.IncludeObject {
  PollOptionInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => PollOption.t;
}

class PollOptionIncludeList extends _is.IncludeList {
  PollOptionIncludeList._({
    _is.WhereExpressionBuilder<PollOptionTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PollOption.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PollOption.t;
}

class PollOptionRepository {
  const PollOptionRepository._();

  /// Returns a list of [PollOption]s matching the given query parameters.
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
  Future<List<PollOption>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PollOptionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PollOptionTable>? orderBy,
    _is.OrderByListBuilder<PollOptionTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PollOption>(
      where: where?.call(PollOption.t),
      orderBy: orderBy?.call(PollOption.t),
      orderByList: orderByList?.call(PollOption.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PollOption]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `PollOption.t`.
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
  _ida.Stream<List<PollOption>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PollOptionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PollOptionTable>? orderBy,
    _is.OrderByListBuilder<PollOptionTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PollOption>(
      where: where?.call(PollOption.t),
      orderBy: orderBy?.call(PollOption.t),
      orderByList: orderByList?.call(PollOption.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PollOption] matching the given query parameters.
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
  Future<PollOption?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PollOptionTable>? where,
    int? offset,
    _is.OrderByBuilder<PollOptionTable>? orderBy,
    _is.OrderByListBuilder<PollOptionTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PollOption>(
      where: where?.call(PollOption.t),
      orderBy: orderBy?.call(PollOption.t),
      orderByList: orderByList?.call(PollOption.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PollOption] by its [id] or null if no such row exists.
  Future<PollOption?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PollOption>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PollOption]s in the list and returns the inserted rows.
  ///
  /// The returned [PollOption]s will have their `id` fields set.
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
  Future<List<PollOption>> insert(
    _is.DatabaseSession session,
    List<PollOption> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PollOption>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PollOption] and returns the inserted row.
  ///
  /// The returned [PollOption] will have its `id` field set.
  Future<PollOption> insertRow(
    _is.DatabaseSession session,
    PollOption row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PollOption>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PollOption]s in the list and returns the resulting rows.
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
  /// The returned [PollOption]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PollOption>> upsert(
    _is.DatabaseSession session,
    List<PollOption> rows, {
    required _is.ColumnSelections<PollOptionTable> conflictColumns,
    _is.ColumnSelections<PollOptionTable>? updateColumns,
    _is.WhereExpressionBuilder<PollOptionTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PollOption>(
      rows,
      conflictColumns: conflictColumns(PollOption.t),
      updateColumns: updateColumns?.call(PollOption.t),
      updateWhere: updateWhere?.call(PollOption.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PollOption] and returns the resulting row.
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
  /// The returned [PollOption] will have its `id` field set.
  Future<PollOption?> upsertRow(
    _is.DatabaseSession session,
    PollOption row, {
    required _is.ColumnSelections<PollOptionTable> conflictColumns,
    _is.ColumnSelections<PollOptionTable>? updateColumns,
    _is.WhereExpressionBuilder<PollOptionTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PollOption>(
      row,
      conflictColumns: conflictColumns(PollOption.t),
      updateColumns: updateColumns?.call(PollOption.t),
      updateWhere: updateWhere?.call(PollOption.t),
      transaction: transaction,
    );
  }

  /// Updates all [PollOption]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PollOption>> update(
    _is.DatabaseSession session,
    List<PollOption> rows, {
    _is.ColumnSelections<PollOptionTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PollOption>(
      rows,
      columns: columns?.call(PollOption.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PollOption]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PollOption> updateRow(
    _is.DatabaseSession session,
    PollOption row, {
    _is.ColumnSelections<PollOptionTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PollOption>(
      row,
      columns: columns?.call(PollOption.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PollOption] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PollOption?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PollOptionUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PollOption>(
      id,
      columnValues: columnValues(PollOption.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PollOption]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PollOption>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PollOptionUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<PollOptionTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PollOptionTable>? orderBy,
    _is.OrderByListBuilder<PollOptionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PollOption>(
      columnValues: columnValues(PollOption.t.updateTable),
      where: where(PollOption.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PollOption.t),
      orderByList: orderByList?.call(PollOption.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PollOption]s in the list and returns the deleted rows.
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
  Future<List<PollOption>> delete(
    _is.DatabaseSession session,
    List<PollOption> rows, {
    _is.OrderByBuilder<PollOptionTable>? orderBy,
    _is.OrderByListBuilder<PollOptionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PollOption>(
      rows,
      orderBy: orderBy?.call(PollOption.t),
      orderByList: orderByList?.call(PollOption.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PollOption].
  Future<PollOption> deleteRow(
    _is.DatabaseSession session,
    PollOption row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PollOption>(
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
  Future<List<PollOption>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PollOptionTable> where,
    _is.OrderByBuilder<PollOptionTable>? orderBy,
    _is.OrderByListBuilder<PollOptionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PollOption>(
      where: where(PollOption.t),
      orderBy: orderBy?.call(PollOption.t),
      orderByList: orderByList?.call(PollOption.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PollOptionTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PollOption>(
      where: where?.call(PollOption.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PollOption] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PollOptionTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PollOption>(
      where: where(PollOption.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
