import 'package:sqflite/sqflite.dart';
import 'package:staily_app/data/database/seed_data.dart';
import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/data/models/outfit.dart';
import 'package:staily_app/data/models/packing_item.dart';
import 'package:staily_app/data/models/profile.dart';
import 'package:staily_app/data/models/trip.dart';
import 'package:staily_app/data/models/user.dart';
import 'package:staily_app/data/repositories/app_repository.dart';
import 'package:staily_app/data/repositories/clothing_repository.dart';
import 'package:staily_app/data/repositories/outfit_repository.dart';
import 'package:staily_app/data/repositories/user_repository.dart';
import 'package:staily_app/data/repositories/trip_repository.dart';

/// The database behind [AppRepository]. Screens read synchronously, so this
/// keeps a copy in memory and refreshes it after every write.
class SqliteAppRepository implements AppRepository {
  /// Rows of the guest user, until sign-in is connected.
  static const _userId = '';

  final ClothingRepository _clothing;
  final OutfitRepository _outfitStore;
  final UserRepository _users;
  User? _guest;
  final TripRepository _tripStore;
  List<ClothingItem> _items = [];
  List<Outfit> _outfits = [];
  List<Trip> _trips = [];

  SqliteAppRepository._(Database db)
      : _clothing = ClothingRepository(db),
        _outfitStore = OutfitRepository(db),
        _users = UserRepository(db),
        _tripStore = TripRepository(db);

  static Future<SqliteAppRepository> load(Database db) async {
    final repository = SqliteAppRepository._(db);
    await repository._reload();
    return repository;
  }

  Future<void> _reload() async {
    _items = await _clothing.getAll(_userId);
    _outfits = await _outfitStore.getAll(_userId);
    _guest = await _users.getById(_userId);
    _trips = await _tripStore.getAll(_userId);
  }

  @override
  List<ClothingItem> getClothingItems() => List.unmodifiable(_items);

  @override
  List<ClothingItem> getFavoriteItems() =>
      _items.where((i) => i.isFavorite).toList();

  @override
  Future<void> addClothingItem(ClothingItem item) async {
    await _clothing.add(item);
    await _reload();
  }

  @override
  Future<void> updateClothingItem(ClothingItem item) async {
    await _clothing.update(item);
    await _reload();
  }

  /// Foreign keys also remove the item from any outfit that used it.
  @override
  Future<void> deleteClothingItem(String id) async {
    await _clothing.delete(id);
    await _reload();
  }

  @override
  Future<void> toggleFavoriteItem(String id) async {
    final item = await _clothing.getById(id);
    if (item == null) return;
    item.isFavorite = !item.isFavorite;
    await updateClothingItem(item);
  }

  @override
  List<Outfit> getOutfits({String? occasion, String? weather, String? style}) =>
      _outfits
          .where((o) =>
              (occasion == null || o.occasion == occasion) &&
              (style == null || o.style == style) &&
              (weather == null || o.weather.contains(weather)))
          .toList();

  @override
  List<Outfit> getSavedOutfits() => _outfits.where((o) => o.isSaved).toList();

  @override
  Future<void> addOutfit(Outfit outfit) async {
    await _outfitStore.add(outfit);
    await _reload();
  }

  @override
  Future<void> saveOutfit(String id) async {
    final outfit = await _outfitStore.getById(id);
    if (outfit == null) return;
    outfit.isSaved = true;
    await _outfitStore.update(outfit);
    await _reload();
  }

  @override
  Future<void> removeSavedOutfit(String id) async {
    final outfit = await _outfitStore.getById(id);
    if (outfit == null) return;
    outfit.isSaved = false;
    await _outfitStore.update(outfit);
    await _reload();
  }

  @override
  List<Trip> getTrips() => List.unmodifiable(_trips);

  @override
  Future<void> addTrip(Trip trip) async {
    await _tripStore.add(trip);
    await _reload();
  }

  @override
  Future<void> deleteTrip(String id) async {
    await _tripStore.delete(id);
    await _reload();
  }

  @override
  Future<void> setPackingItemChecked(String itemId, bool isChecked) async {
    await _tripStore.setItemChecked(itemId, isChecked);
    await _reload();
  }

  @override
  Future<void> addPackingItem(String tripId, PackingItem item) async {
    await _tripStore.addItem(tripId, item);
    await _reload();
  }

  @override
  Future<void> deletePackingItem(String itemId) async {
    await _tripStore.deleteItem(itemId);
    await _reload();
  }

  @override
  List<PackingItem> generatePackingList(Trip trip) => buildPackingList(trip);

  @override
  Profile getProfile() {
    final guest = _guest;
    if (guest == null) return demoProfile;
    return Profile(
      id: guest.id,
      name: guest.name,
      email: demoProfile.email,
      avatarPath: guest.avatarPath,
      preferredStyle: guest.preferredStyle,
      location: guest.location,
    );
  }

  /// Until sign-in is connected, the edits are kept in one guest row.
  @override
  Future<void> updateProfile(Profile profile) async {
    final guest = User(
      id: _userId,
      name: profile.name,
      email: '',
      passwordHash: '',
      salt: '',
      avatarPath: profile.avatarPath,
      preferredStyle: profile.preferredStyle,
      location: profile.location,
    );
    if (_guest == null) {
      await _users.add(guest);
    } else {
      await _users.update(guest);
    }
    await _reload();
  }
}
