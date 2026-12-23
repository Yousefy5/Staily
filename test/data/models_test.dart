import 'package:flutter_test/flutter_test.dart';
import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/data/models/outfit.dart';
import 'package:staily_app/data/models/outfit_piece.dart';
import 'package:staily_app/data/models/packing_item.dart';
import 'package:staily_app/data/models/saved_look.dart';
import 'package:staily_app/data/models/trip.dart';
import 'package:staily_app/data/models/user.dart';

void main() {
  test('ClothingItem survives a round trip', () {
    final item = ClothingItem(
      id: 'i1',
      userId: 'u1',
      name: 'Tee',
      type: 'top',
      color: 'white',
      season: 'summer',
      imagePath: 'a.jpg',
      fitsWith: ['i2', 'i3'],
      isFavorite: true,
      wearCount: 4,
    );
    final copy = ClothingItem.fromMap(item.toMap());
    expect(copy.toMap(), item.toMap());
    expect(copy.fitsWith, ['i2', 'i3']);
    expect(copy.isFavorite, isTrue);
  });

  test('Outfit and its pieces survive a round trip', () {
    const piece = OutfitPiece(clothingItemId: 'i1', role: 'top');
    final outfit = Outfit(
      id: 'o1',
      name: 'Casual',
      pieces: const [piece],
      occasion: 'casual',
      style: 'minimal',
      weather: 'Sunny',
      isSaved: true,
    );
    final copy = Outfit.fromMap(
      outfit.toMap(),
      pieces: [OutfitPiece.fromMap(piece.toMap(outfit.id))],
    );
    expect(copy.toMap(), outfit.toMap());
    expect(copy.pieces.single.clothingItemId, 'i1');
  });

  test('Trip and its packing list survive a round trip', () {
    final packed = PackingItem(
      id: 'p1',
      name: 'Charger',
      category: 'essentials',
      isChecked: true,
    );
    const trip = Trip(
      id: 't1',
      destination: 'Cairo',
      days: 2,
      activities: ['cafe'],
    );
    final copy = Trip.fromMap(
      trip.toMap(),
      packingList: [PackingItem.fromMap(packed.toMap(trip.id))],
    );
    expect(copy.toMap(), trip.toMap());
    expect(copy.packingList.single.isChecked, isTrue);
  });

  test('User and SavedLook survive a round trip', () {
    const user = User(
      id: 'u1',
      name: 'Sandy',
      email: 'sandy@example.com',
      passwordHash: 'hash',
      salt: 'salt',
    );
    expect(User.fromMap(user.toMap()).toMap(), user.toMap());

    final look = SavedLook(
      id: 's1',
      userId: 'u1',
      outfitId: 'o1',
      savedAt: DateTime(2026, 12, 22, 15, 30),
    );
    expect(SavedLook.fromMap(look.toMap()).savedAt, look.savedAt);
  });
}
