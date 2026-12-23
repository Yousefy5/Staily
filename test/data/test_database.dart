import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:staily_app/data/database/app_database.dart';

/// The real app database on the desktop SQLite, without the seed data, so
/// each test starts empty and runs against the real tables and foreign keys.
Future<Database> openTestDatabase([String path = inMemoryDatabasePath]) {
  sqfliteFfiInit();
  return AppDatabase.open(
    factory: databaseFactoryFfi,
    path: path,
    seed: false,
  );
}
