import 'package:sqflite/sqflite.dart';
import 'package:staily_app/data/database/dao/dao.dart';
import 'package:staily_app/data/models/clothing_item.dart';

class ClothingRepository {
  final Dao<ClothingItem> _dao;

  ClothingRepository(Database db)
      : _dao = Dao<ClothingItem>(
          db,
          table: 'clothing_items',
          toMap: (item) => item.toMap(),
          fromMap: ClothingItem.fromMap,
        );

  Future<void> add(ClothingItem item) => _dao.insert(item);
  Future<ClothingItem?> getById(String id) => _dao.findById(id);
  Future<List<ClothingItem>> getAll(String userId) =>
      _dao.findWhere('user_id = ?', [userId]);
  Future<void> update(ClothingItem item) => _dao.update(item.id, item);
  Future<void> delete(String id) => _dao.delete(id);
}
