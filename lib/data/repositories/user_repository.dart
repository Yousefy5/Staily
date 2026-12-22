import 'package:sqflite/sqflite.dart';
import 'package:staily_app/data/database/dao/dao.dart';
import 'package:staily_app/data/models/user.dart';

class UserRepository {
  final Dao<User> _dao;

  UserRepository(Database db)
      : _dao = Dao<User>(
          db,
          table: 'users',
          toMap: (user) => user.toMap(),
          fromMap: User.fromMap,
        );

  Future<void> add(User user) => _dao.insert(user);
  Future<User?> getById(String id) => _dao.findById(id);

  Future<User?> getByEmail(String email) async {
    final users = await _dao.findWhere('email = ?', [email]);
    return users.isEmpty ? null : users.first;
  }

  Future<void> update(User user) => _dao.update(user.id, user);
  Future<void> delete(String id) => _dao.delete(id);
}
