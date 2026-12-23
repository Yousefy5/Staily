import 'package:sqflite/sqflite.dart';

/// Talks to ONE table. It knows SQL; it knows nothing about screens.
class Dao<T> {
  final Database db;
  final String table;
  final Map<String, Object?> Function(T value) toMap;
  final T Function(Map<String, Object?> map) fromMap;

  const Dao(
    this.db, {
    required this.table,
    required this.toMap,
    required this.fromMap,
  });

  Future<void> insert(T value) async {
    await db.insert(table, toMap(value));
  }

  Future<T?> findById(String id) async {
    final rows = await db.query(table, where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : fromMap(rows.first);
  }

  Future<List<T>> findWhere([String? where, List<Object?>? args]) async {
    final rows = await db.query(table, where: where, whereArgs: args);
    return rows.map(fromMap).toList();
  }

  Future<void> update(String id, T value) async {
    await db.update(table, toMap(value), where: 'id = ?', whereArgs: [id]);
  }

  Future<void> delete(String id) async {
    await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }
}
