import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:staily_app/data/database/app_database.dart';
import 'package:staily_app/data/database/seed_data.dart';
import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/data/repositories/sqlite_app_repository.dart';
import 'package:staily_app/logic/services/image_storage.dart';

ClothingItem tee() => ClothingItem(
      id: 'new',
      name: 'Test Tee',
      type: 'top',
      color: 'green',
      season: 'summer',
      imagePath: '',
    );

void main() {
  late Directory dir;
  late String path;

  setUpAll(sqfliteFfiInit);
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('staily');
    path = '${dir.path}${Platform.pathSeparator}app.db';
  });
  tearDown(() => dir.delete(recursive: true));

  Future<Database> open({int? version, bool seed = true}) => AppDatabase.open(
        factory: databaseFactoryFfi,
        path: path,
        version: version,
        seed: seed,
      );

  test('seeds once and keeps changes after a restart', () async {
    var db = await open();
    var repository = await SqliteAppRepository.load(db);
    final count = seedClothingItems().length;
    expect(repository.getClothingItems(), hasLength(count));

    await repository.addClothingItem(tee());
    await repository.deleteClothingItem('i1');
    await repository.toggleFavoriteItem('i2');
    await repository.saveOutfit('o1');
    await db.close();

    db = await open();
    repository = await SqliteAppRepository.load(db);
    final ids = repository.getClothingItems().map((i) => i.id);
    expect(ids, hasLength(count));
    expect(ids, contains('new'));
    expect(ids, isNot(contains('i1')));
    expect(repository.getFavoriteItems().single.id, 'i2');
    expect(repository.getSavedOutfits().single.id, 'o1');
    await db.close();
  });

  test('foreign keys reject orphans and cascade on delete', () async {
    final db = await open();
    await expectLater(
      db.insert('outfit_pieces',
          {'outfit_id': 'o1', 'clothing_item_id': 'nope', 'role': 'top'}),
      throwsA(isA<DatabaseException>()),
    );
    await db.delete('clothing_items', where: 'id = ?', whereArgs: ['i1']);
    expect(
      await db.query('outfit_pieces',
          where: 'clothing_item_id = ?', whereArgs: ['i1']),
      isEmpty,
    );
    await db.close();
  });

  test('upgrading from version 1 keeps the data', () async {
    var db = await open(version: 1, seed: false);
    await db.insert('clothing_items', tee().toMap());
    await db.close();

    db = await open(seed: false);
    expect(await db.getVersion(), AppDatabase.latestVersion);
    expect(await db.query('clothing_items'), hasLength(1));
    expect(
      await db.query('sqlite_master',
          where: 'name = ?', whereArgs: ['idx_clothing_user']),
      hasLength(1),
    );
    await db.close();
  });

  test('image storage copies, resolves and deletes photos', () async {
    final source = File('${dir.path}${Platform.pathSeparator}photo.JPG');
    await source.writeAsBytes([1, 2, 3]);
    final storage = ImageStorage(dir);

    final stored = await storage.save(source.path, 'new');
    expect(ImageStorage.isStored(stored), isTrue);
    expect(stored, endsWith('.jpg'));
    expect(await storage.fileFor(stored).readAsBytes(), [1, 2, 3]);

    await storage.delete(stored);
    expect(storage.fileFor(stored).existsSync(), isFalse);
    await storage.delete(stored); // already gone: no error
    await storage.delete('assets/logo/logo.png'); // not ours: ignored
  });
}
