import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// A copy of the schema for tests only. Replace it with the app database
/// once it exists, so the tests run against the real tables.
const _schema = [
  '''CREATE TABLE users (id TEXT PRIMARY KEY, name TEXT, email TEXT UNIQUE,
     password_hash TEXT, salt TEXT, avatar_path TEXT, preferred_style TEXT,
     location TEXT)''',
  '''CREATE TABLE clothing_items (id TEXT PRIMARY KEY, user_id TEXT, name TEXT,
     type TEXT, color TEXT, season TEXT, image_path TEXT, brand TEXT,
     material TEXT, fits_with TEXT, is_favorite INTEGER, wear_count INTEGER)''',
  '''CREATE TABLE outfits (id TEXT PRIMARY KEY, user_id TEXT, name TEXT,
     occasion TEXT, style TEXT, weather TEXT, is_saved INTEGER,
     is_favorite INTEGER)''',
  '''CREATE TABLE outfit_pieces (outfit_id TEXT, clothing_item_id TEXT,
     role TEXT)''',
  '''CREATE TABLE trips (id TEXT PRIMARY KEY, user_id TEXT, destination TEXT,
     days INTEGER, activities TEXT, weather TEXT)''',
  '''CREATE TABLE packing_items (id TEXT PRIMARY KEY, trip_id TEXT, name TEXT,
     category TEXT, is_checked INTEGER)''',
  '''CREATE TABLE saved_looks (id TEXT PRIMARY KEY, user_id TEXT,
     outfit_id TEXT, saved_at TEXT)''',
];

Future<Database> openTestDatabase([String path = inMemoryDatabasePath]) {
  sqfliteFfiInit();
  return databaseFactoryFfi.openDatabase(
    path,
    options: OpenDatabaseOptions(
      version: 1,
      singleInstance: false,
      onCreate: (db, _) async {
        for (final table in _schema) {
          await db.execute(table);
        }
      },
    ),
  );
}
