import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:staily_app/data/database/seed_data.dart';

/// Opens the app database, creates and upgrades the tables, and seeds it.
///
/// To change the schema, add a new list to [_migrations]. Never edit one that
/// has shipped: phones that already ran it will not run it again.
///
/// `user_id` has no foreign key on purpose: until sign-in is connected, rows
/// belong to the guest user '' which has no row in `users`.
abstract class AppDatabase {
  static const fileName = 'staily.db';

  /// Entry `i` upgrades the database from version `i` to `i + 1`.
  static const List<List<String>> _migrations = [
    // 1: tables.
    [
      '''CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL,
        avatar_path TEXT NOT NULL DEFAULT '',
        preferred_style TEXT NOT NULL DEFAULT '',
        location TEXT NOT NULL DEFAULT '')''',
      '''CREATE TABLE clothing_items (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL DEFAULT '',
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        color TEXT NOT NULL,
        season TEXT NOT NULL,
        image_path TEXT NOT NULL,
        brand TEXT NOT NULL DEFAULT '',
        material TEXT NOT NULL DEFAULT '',
        fits_with TEXT NOT NULL DEFAULT '[]',
        is_favorite INTEGER NOT NULL DEFAULT 0,
        wear_count INTEGER NOT NULL DEFAULT 0)''',
      '''CREATE TABLE outfits (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL DEFAULT '',
        name TEXT NOT NULL,
        occasion TEXT NOT NULL,
        style TEXT NOT NULL,
        weather TEXT NOT NULL DEFAULT '',
        is_saved INTEGER NOT NULL DEFAULT 0,
        is_favorite INTEGER NOT NULL DEFAULT 0)''',
      '''CREATE TABLE outfit_pieces (
        outfit_id TEXT NOT NULL REFERENCES outfits (id) ON DELETE CASCADE,
        clothing_item_id TEXT NOT NULL
          REFERENCES clothing_items (id) ON DELETE CASCADE,
        role TEXT NOT NULL,
        PRIMARY KEY (outfit_id, clothing_item_id))''',
      '''CREATE TABLE trips (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL DEFAULT '',
        destination TEXT NOT NULL,
        days INTEGER NOT NULL,
        activities TEXT NOT NULL DEFAULT '[]',
        weather TEXT NOT NULL DEFAULT '')''',
      '''CREATE TABLE packing_items (
        id TEXT PRIMARY KEY,
        trip_id TEXT NOT NULL REFERENCES trips (id) ON DELETE CASCADE,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        is_checked INTEGER NOT NULL DEFAULT 0)''',
      '''CREATE TABLE saved_looks (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL DEFAULT '',
        outfit_id TEXT NOT NULL REFERENCES outfits (id) ON DELETE CASCADE,
        saved_at TEXT NOT NULL)''',
      'CREATE TABLE app_meta (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
    ],
    // 2: indexes for the lookups the repositories make.
    [
      'CREATE INDEX idx_clothing_user ON clothing_items (user_id)',
      'CREATE INDEX idx_outfits_user ON outfits (user_id)',
      'CREATE INDEX idx_pieces_item ON outfit_pieces (clothing_item_id)',
      'CREATE INDEX idx_packing_trip ON packing_items (trip_id)',
    ],
  ];

  static int get latestVersion => _migrations.length;

  /// [factory] and [path] are for tests. [version] lets a test create an old
  /// database and then upgrade it.
  static Future<Database> open({
    DatabaseFactory? factory,
    String? path,
    int? version,
    bool seed = true,
  }) async {
    final dbFactory = factory ?? databaseFactory;
    final target = version ?? latestVersion;
    final db = await dbFactory.openDatabase(
      path ?? p.join(await dbFactory.getDatabasesPath(), fileName),
      options: OpenDatabaseOptions(
        version: target,
        singleInstance: false,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, newVersion) => _migrate(db, 0, newVersion),
        onUpgrade: _migrate,
      ),
    );
    if (seed) await _seedOnce(db);
    return db;
  }

  static Future<void> _migrate(Database db, int from, int to) async {
    for (var v = from; v < to; v++) {
      for (final statement in _migrations[v]) {
        await db.execute(statement);
      }
    }
  }

  /// A stored flag, not "is the table empty", so that items the user deleted
  /// do not come back on the next start. One transaction: all or nothing.
  static Future<void> _seedOnce(Database db) => db.transaction((txn) async {
        final done = await txn
            .query('app_meta', where: 'key = ?', whereArgs: ['seeded']);
        if (done.isNotEmpty) return;
        for (final item in seedClothingItems()) {
          await txn.insert('clothing_items', item.toMap());
        }
        for (final outfit in seedOutfits()) {
          await txn.insert('outfits', outfit.toMap());
          for (final piece in outfit.pieces) {
            await txn.insert('outfit_pieces', piece.toMap(outfit.id));
          }
        }
        await txn.insert('app_meta', {'key': 'seeded', 'value': '1'});
      });
}
