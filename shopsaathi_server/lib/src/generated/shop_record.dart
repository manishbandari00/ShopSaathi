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

abstract class ShopRecord
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  ShopRecord._({
    this.id,
    required this.owner,
    required this.revision,
    required this.payload,
  });

  factory ShopRecord({
    int? id,
    required String owner,
    required int revision,
    required String payload,
  }) = _ShopRecordImpl;

  factory ShopRecord.fromJson(Map<String, dynamic> jsonSerialization) {
    return ShopRecord(
      id: jsonSerialization['id'] as int?,
      owner: jsonSerialization['owner'] as String,
      revision: jsonSerialization['revision'] as int,
      payload: jsonSerialization['payload'] as String,
    );
  }

  static final t = ShopRecordTable();

  static const db = ShopRecordRepository._();

  @override
  int? id;

  String owner;

  int revision;

  String payload;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ShopRecord]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ShopRecord copyWith({
    int? id,
    String? owner,
    int? revision,
    String? payload,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ShopRecord',
      if (id != null) 'id': id,
      'owner': owner,
      'revision': revision,
      'payload': payload,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ShopRecord',
      if (id != null) 'id': id,
      'owner': owner,
      'revision': revision,
      'payload': payload,
    };
  }

  static ShopRecordInclude include() {
    return ShopRecordInclude._();
  }

  static ShopRecordIncludeList includeList({
    _is.WhereExpressionBuilder<ShopRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ShopRecordTable>? orderBy,
    _is.OrderByListBuilder<ShopRecordTable>? orderByList,
    ShopRecordInclude? include,
  }) {
    return ShopRecordIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ShopRecord.t),
      orderByList: orderByList?.call(ShopRecord.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ShopRecordImpl extends ShopRecord {
  _ShopRecordImpl({
    int? id,
    required String owner,
    required int revision,
    required String payload,
  }) : super._(
         id: id,
         owner: owner,
         revision: revision,
         payload: payload,
       );

  /// Returns a shallow copy of this [ShopRecord]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ShopRecord copyWith({
    Object? id = _Undefined,
    String? owner,
    int? revision,
    String? payload,
  }) {
    return ShopRecord(
      id: id is int? ? id : this.id,
      owner: owner ?? this.owner,
      revision: revision ?? this.revision,
      payload: payload ?? this.payload,
    );
  }
}

class ShopRecordUpdateTable extends _is.UpdateTable<ShopRecordTable> {
  ShopRecordUpdateTable(super.table);

  _is.ColumnValue<String, String> owner(String value) => _is.ColumnValue(
    table.owner,
    value,
  );

  _is.ColumnValue<int, int> revision(int value) => _is.ColumnValue(
    table.revision,
    value,
  );

  _is.ColumnValue<String, String> payload(String value) => _is.ColumnValue(
    table.payload,
    value,
  );
}

class ShopRecordTable extends _is.Table<int?> {
  ShopRecordTable({super.tableRelation}) : super(tableName: 'shop_record') {
    updateTable = ShopRecordUpdateTable(this);
    owner = _is.ColumnString(
      'owner',
      this,
    );
    revision = _is.ColumnInt(
      'revision',
      this,
    );
    payload = _is.ColumnString(
      'payload',
      this,
    );
  }

  late final ShopRecordUpdateTable updateTable;

  late final _is.ColumnString owner;

  late final _is.ColumnInt revision;

  late final _is.ColumnString payload;

  @override
  List<_is.Column> get columns => [
    id,
    owner,
    revision,
    payload,
  ];
}

class ShopRecordInclude extends _is.IncludeObject {
  ShopRecordInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ShopRecord.t;
}

class ShopRecordIncludeList extends _is.IncludeList {
  ShopRecordIncludeList._({
    _is.WhereExpressionBuilder<ShopRecordTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ShopRecord.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ShopRecord.t;
}

class ShopRecordRepository {
  const ShopRecordRepository._();

  /// Returns a list of [ShopRecord]s matching the given query parameters.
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
  Future<List<ShopRecord>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ShopRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ShopRecordTable>? orderBy,
    _is.OrderByListBuilder<ShopRecordTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ShopRecord>(
      where: where?.call(ShopRecord.t),
      orderBy: orderBy?.call(ShopRecord.t),
      orderByList: orderByList?.call(ShopRecord.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ShopRecord]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ShopRecord.t`.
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
  _ida.Stream<List<ShopRecord>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ShopRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ShopRecordTable>? orderBy,
    _is.OrderByListBuilder<ShopRecordTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ShopRecord>(
      where: where?.call(ShopRecord.t),
      orderBy: orderBy?.call(ShopRecord.t),
      orderByList: orderByList?.call(ShopRecord.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ShopRecord] matching the given query parameters.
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
  Future<ShopRecord?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ShopRecordTable>? where,
    int? offset,
    _is.OrderByBuilder<ShopRecordTable>? orderBy,
    _is.OrderByListBuilder<ShopRecordTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ShopRecord>(
      where: where?.call(ShopRecord.t),
      orderBy: orderBy?.call(ShopRecord.t),
      orderByList: orderByList?.call(ShopRecord.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ShopRecord] by its [id] or null if no such row exists.
  Future<ShopRecord?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ShopRecord>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ShopRecord]s in the list and returns the inserted rows.
  ///
  /// The returned [ShopRecord]s will have their `id` fields set.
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
  Future<List<ShopRecord>> insert(
    _is.DatabaseSession session,
    List<ShopRecord> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ShopRecord>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ShopRecord] and returns the inserted row.
  ///
  /// The returned [ShopRecord] will have its `id` field set.
  Future<ShopRecord> insertRow(
    _is.DatabaseSession session,
    ShopRecord row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ShopRecord>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ShopRecord]s in the list and returns the resulting rows.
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
  /// The returned [ShopRecord]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ShopRecord>> upsert(
    _is.DatabaseSession session,
    List<ShopRecord> rows, {
    required _is.ColumnSelections<ShopRecordTable> conflictColumns,
    _is.ColumnSelections<ShopRecordTable>? updateColumns,
    _is.WhereExpressionBuilder<ShopRecordTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ShopRecord>(
      rows,
      conflictColumns: conflictColumns(ShopRecord.t),
      updateColumns: updateColumns?.call(ShopRecord.t),
      updateWhere: updateWhere?.call(ShopRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ShopRecord] and returns the resulting row.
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
  /// The returned [ShopRecord] will have its `id` field set.
  Future<ShopRecord?> upsertRow(
    _is.DatabaseSession session,
    ShopRecord row, {
    required _is.ColumnSelections<ShopRecordTable> conflictColumns,
    _is.ColumnSelections<ShopRecordTable>? updateColumns,
    _is.WhereExpressionBuilder<ShopRecordTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ShopRecord>(
      row,
      conflictColumns: conflictColumns(ShopRecord.t),
      updateColumns: updateColumns?.call(ShopRecord.t),
      updateWhere: updateWhere?.call(ShopRecord.t),
      transaction: transaction,
    );
  }

  /// Updates all [ShopRecord]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ShopRecord>> update(
    _is.DatabaseSession session,
    List<ShopRecord> rows, {
    _is.ColumnSelections<ShopRecordTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ShopRecord>(
      rows,
      columns: columns?.call(ShopRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ShopRecord]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ShopRecord> updateRow(
    _is.DatabaseSession session,
    ShopRecord row, {
    _is.ColumnSelections<ShopRecordTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ShopRecord>(
      row,
      columns: columns?.call(ShopRecord.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ShopRecord] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ShopRecord?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ShopRecordUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ShopRecord>(
      id,
      columnValues: columnValues(ShopRecord.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ShopRecord]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ShopRecord>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ShopRecordUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ShopRecordTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ShopRecordTable>? orderBy,
    _is.OrderByListBuilder<ShopRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ShopRecord>(
      columnValues: columnValues(ShopRecord.t.updateTable),
      where: where(ShopRecord.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ShopRecord.t),
      orderByList: orderByList?.call(ShopRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ShopRecord]s in the list and returns the deleted rows.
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
  Future<List<ShopRecord>> delete(
    _is.DatabaseSession session,
    List<ShopRecord> rows, {
    _is.OrderByBuilder<ShopRecordTable>? orderBy,
    _is.OrderByListBuilder<ShopRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ShopRecord>(
      rows,
      orderBy: orderBy?.call(ShopRecord.t),
      orderByList: orderByList?.call(ShopRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ShopRecord].
  Future<ShopRecord> deleteRow(
    _is.DatabaseSession session,
    ShopRecord row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ShopRecord>(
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
  Future<List<ShopRecord>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ShopRecordTable> where,
    _is.OrderByBuilder<ShopRecordTable>? orderBy,
    _is.OrderByListBuilder<ShopRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ShopRecord>(
      where: where(ShopRecord.t),
      orderBy: orderBy?.call(ShopRecord.t),
      orderByList: orderByList?.call(ShopRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ShopRecordTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ShopRecord>(
      where: where?.call(ShopRecord.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ShopRecord] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ShopRecordTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ShopRecord>(
      where: where(ShopRecord.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
