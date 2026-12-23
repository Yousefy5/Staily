import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/data/models/outfit.dart';
import 'package:staily_app/data/models/outfit_piece.dart';
import 'package:staily_app/data/models/packing_item.dart';
import 'package:staily_app/data/models/saved_look.dart';
import 'package:staily_app/data/models/trip.dart';
import 'package:staily_app/data/models/user.dart';
import 'package:staily_app/data/repositories/clothing_repository.dart';
import 'package:staily_app/data/repositories/outfit_repository.dart';
import 'package:staily_app/data/repositories/saved_look_repository.dart';
import 'package:staily_app/data/repositories/trip_repository.dart';
import 'package:staily_app/data/repositories/user_repository.dart';

import 'test_database.dart';

ClothingItem item(String name) => ClothingItem(
      id: 'i1',
      userId: 'u1',
      name: name,
      type: 'top',
      color: 'white',
      season: 'summer',
      imagePath: 'a.jpg',
    );

Outfit outfit(String role) => Outfit(
      id: 'o1',
      userId: 'u1',
      name: 'Casual',
      pieces: [OutfitPiece(clothingItemId: 'i1', role: role)],
      occasion: 'casual',
      style: 'minimal',
      weather: 'Sunny',
    );

Trip trip(List<PackingItem> list) => Trip(
      id: 't1',
      userId: 'u1',
      destination: 'Cairo',
      days: 2,
      activities: const ['cafe'],
      packingList: list,
    );

void main() {
  late Database db;

  setUp(() async => db = await openTestDatabase());
  tearDown(() => db.close());

  test('user: add, find by email, edit, delete', () async {
    final repo = UserRepository(db);
    const user = User(
        id: 'u1',
        name: 'Sandy',
        email: 's@example.com',
        passwordHash: 'h',
        salt: 's');
    await repo.add(user);
    expect((await repo.getByEmail('s@example.com'))?.id, 'u1');
    await repo.update(User.fromMap({...user.toMap(), 'name': 'New'}));
    expect((await repo.getById('u1'))?.name, 'New');
    await repo.delete('u1');
    expect(await repo.getById('u1'), isNull);
  });

  test('clothing item: add, edit, delete, only for its owner', () async {
    final repo = ClothingRepository(db);
    await repo.add(item('Tee'));
    expect(await repo.getAll('someone else'), isEmpty);
    await repo.update(item('Shirt'));
    expect((await repo.getAll('u1')).single.name, 'Shirt');
    await repo.delete('i1');
    expect(await repo.getAll('u1'), isEmpty);
  });

  test('outfit: pieces are replaced on edit and removed on delete', () async {
    // A piece must point to a clothing item that exists.
    await ClothingRepository(db).add(item('Tee'));
    final repo = OutfitRepository(db);
    await repo.add(outfit('top'));
    await repo.update(outfit('outer'));
    expect((await repo.getById('o1'))?.pieces.single.role, 'outer');
    await repo.delete('o1');
    expect(await repo.getAll('u1'), isEmpty);
    expect(await db.query('outfit_pieces'), isEmpty);
  });

  test('trip: packing list is edited and removed with the trip', () async {
    final repo = TripRepository(db);
    final charger =
        PackingItem(id: 'p1', name: 'Charger', category: 'essentials');
    await repo.add(trip([charger]));
    charger.isChecked = true;
    await repo.update(trip([charger]));
    expect((await repo.getById('t1'))!.packingList.single.isChecked, isTrue);
    await repo.delete('t1');
    expect(await db.query('packing_items'), isEmpty);
  });

  test('saved look: add, edit, delete', () async {
    // A saved look must point to an outfit that exists.
    await ClothingRepository(db).add(item('Tee'));
    final outfits = OutfitRepository(db);
    await outfits.add(outfit('top'));
    await outfits.add(Outfit.fromMap({...outfit('top').toMap(), 'id': 'o2'}));
    final repo = SavedLookRepository(db);
    SavedLook look(String outfitId) => SavedLook(
        id: 's1',
        userId: 'u1',
        outfitId: outfitId,
        savedAt: DateTime(2026, 12, 22));
    await repo.add(look('o1'));
    await repo.update(look('o2'));
    expect((await repo.getAll('u1')).single.outfitId, 'o2');
    await repo.delete('s1');
    expect(await repo.getById('s1'), isNull);
  });

  test('data is still there after closing and reopening', () async {
    final dir = await Directory.systemTemp.createTemp('staily');
    final path = '${dir.path}${Platform.pathSeparator}test.db';

    final first = await openTestDatabase(path);
    await ClothingRepository(first).add(item('Tee'));
    await first.close();

    final second = await openTestDatabase(path);
    expect((await ClothingRepository(second).getById('i1'))?.name, 'Tee');
    await second.close();

    await dir.delete(recursive: true);
  });
}
