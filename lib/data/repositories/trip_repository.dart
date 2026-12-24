import 'package:sqflite/sqflite.dart';
import 'package:staily_app/data/models/packing_item.dart';
import 'package:staily_app/data/models/trip.dart';

/// A trip and its packing list are stored in two tables.
class TripRepository {
  final Database _db;

  TripRepository(this._db);

  Future<void> add(Trip trip) => _db.transaction((txn) async {
        await txn.insert('trips', trip.toMap());
        await _insertItems(txn, trip);
      });

  Future<Trip?> getById(String id) async {
    final found = await _load('id = ?', [id]);
    return found.isEmpty ? null : found.first;
  }

  Future<List<Trip>> getAll(String userId) => _load('user_id = ?', [userId]);

  Future<void> update(Trip trip) => _db.transaction((txn) async {
        await txn.update('trips', trip.toMap(),
            where: 'id = ?', whereArgs: [trip.id]);
        await _deleteItems(txn, trip.id);
        await _insertItems(txn, trip);
      });

  Future<void> delete(String id) => _db.transaction((txn) async {
        await _deleteItems(txn, id);
        await txn.delete('trips', where: 'id = ?', whereArgs: [id]);
      });

  /// Ticks or unticks one packing item.
  Future<void> setItemChecked(String itemId, bool isChecked) =>
      _db.update('packing_items', {'is_checked': isChecked ? 1 : 0},
          where: 'id = ?', whereArgs: [itemId]);

  Future<void> addItem(String tripId, PackingItem item) =>
      _db.insert('packing_items', item.toMap(tripId));

  Future<void> deleteItem(String itemId) =>
      _db.delete('packing_items', where: 'id = ?', whereArgs: [itemId]);

  Future<List<Trip>> _load(String where, List<Object?> args) async {
    final rows = await _db.query('trips', where: where, whereArgs: args);
    final trips = <Trip>[];
    for (final row in rows) {
      final items = await _db.query('packing_items',
          where: 'trip_id = ?', whereArgs: [row['id']]);
      trips.add(Trip.fromMap(row,
          packingList: items.map(PackingItem.fromMap).toList()));
    }
    return trips;
  }

  Future<void> _insertItems(Transaction txn, Trip trip) async {
    for (final item in trip.packingList) {
      await txn.insert('packing_items', item.toMap(trip.id));
    }
  }

  Future<void> _deleteItems(Transaction txn, String tripId) async {
    await txn
        .delete('packing_items', where: 'trip_id = ?', whereArgs: [tripId]);
  }
}
