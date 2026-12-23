import 'package:sqflite/sqflite.dart';
import 'package:staily_app/data/database/dao/dao.dart';
import 'package:staily_app/data/models/saved_look.dart';

class SavedLookRepository {
  final Dao<SavedLook> _dao;

  SavedLookRepository(Database db)
      : _dao = Dao<SavedLook>(
          db,
          table: 'saved_looks',
          toMap: (look) => look.toMap(),
          fromMap: SavedLook.fromMap,
        );

  Future<void> add(SavedLook look) => _dao.insert(look);
  Future<SavedLook?> getById(String id) => _dao.findById(id);
  Future<List<SavedLook>> getAll(String userId) =>
      _dao.findWhere('user_id = ?', [userId]);
  Future<void> update(SavedLook look) => _dao.update(look.id, look);
  Future<void> delete(String id) => _dao.delete(id);
}
