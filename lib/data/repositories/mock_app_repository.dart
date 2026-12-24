import 'package:staily_app/data/database/seed_data.dart';
import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/data/models/outfit.dart';
import 'package:staily_app/data/models/packing_item.dart';
import 'package:staily_app/data/models/profile.dart';
import 'package:staily_app/data/models/trip.dart';
import 'package:staily_app/data/repositories/app_repository.dart';

class MockAppRepository implements AppRepository {
  final List<ClothingItem> _items = seedClothingItems();
  final List<Outfit> _outfits = seedOutfits();

  final List<Trip> trips = [
    const Trip(
        id: 't1',
        destination: 'Alexandria',
        days: 3,
        activities: ['beach', 'walk'],
        weather: '26°C Sunny'),
    const Trip(
        id: 't2',
        destination: 'Cairo',
        days: 2,
        activities: ['cafe', 'shopping'],
        weather: '22°C Clear'),
    const Trip(
        id: 't3',
        destination: 'Istanbul',
        days: 5,
        activities: ['sightseeing', 'dinner'],
        weather: '12°C Rainy'),
  ];

  final Set<String> _savedOutfitIds = {};
  Profile _profile = demoProfile;

  @override
  List<ClothingItem> getClothingItems() => List.unmodifiable(_items);

  @override
  List<Outfit> getOutfits({String? occasion, String? weather, String? style}) {
    return _outfits.where((o) {
      final okOccasion = occasion == null || o.occasion == occasion;
      final okStyle = style == null || o.style == style;
      final okWeather = weather == null || o.weather.contains(weather);
      return okOccasion && okStyle && okWeather;
    }).toList();
  }

  @override
  List<Outfit> getSavedOutfits() =>
      _outfits.where((o) => _savedOutfitIds.contains(o.id)).toList();

  @override
  List<ClothingItem> getFavoriteItems() =>
      _items.where((i) => i.isFavorite).toList();

  @override
  List<PackingItem> generatePackingList(Trip trip) => buildPackingList(trip);

  @override
  Profile getProfile() => _profile;

  @override
  Future<void> updateProfile(Profile profile) async {
    _profile = profile;
  }

  @override
  Future<void> toggleFavoriteItem(String id) async {
    final i = _items.indexWhere((e) => e.id == id);
    if (i != -1) _items[i].isFavorite = !_items[i].isFavorite;
  }

  @override
  Future<void> addOutfit(Outfit outfit) async {
    final i = _outfits.indexWhere((o) => o.id == outfit.id);
    if (i == -1) {
      _outfits.add(outfit);
    } else {
      _outfits[i] = outfit;
    }
    if (outfit.isSaved) {
      _savedOutfitIds.add(outfit.id);
    } else {
      _savedOutfitIds.remove(outfit.id);
    }
  }

  @override
  Future<void> saveOutfit(String id) async {
    _savedOutfitIds.add(id);
  }

  @override
  Future<void> removeSavedOutfit(String id) async {
    _savedOutfitIds.remove(id);
  }

  @override
  List<Trip> getTrips() => List.unmodifiable(trips);

  @override
  Future<void> addTrip(Trip trip) async {
    trips.add(trip);
  }

  @override
  Future<void> deleteTrip(String id) async {
    trips.removeWhere((t) => t.id == id);
  }

  @override
  Future<void> setPackingItemChecked(String itemId, bool isChecked) async {
    for (final trip in trips) {
      for (final item in trip.packingList) {
        if (item.id == itemId) item.isChecked = isChecked;
      }
    }
  }

  @override
  Future<void> addPackingItem(String tripId, PackingItem item) async {
    _changePackingList(tripId, (list) => [...list, item]);
  }

  @override
  Future<void> deletePackingItem(String itemId) async {
    for (final trip in List<Trip>.of(trips)) {
      _changePackingList(
          trip.id, (list) => list.where((i) => i.id != itemId).toList());
    }
  }

  /// Trips are immutable, so the changed trip replaces the old one.
  void _changePackingList(
    String tripId,
    List<PackingItem> Function(List<PackingItem> list) change,
  ) {
    final index = trips.indexWhere((t) => t.id == tripId);
    if (index == -1) return;
    final old = trips[index];
    trips[index] = Trip(
      id: old.id,
      userId: old.userId,
      destination: old.destination,
      days: old.days,
      activities: old.activities,
      weather: old.weather,
      packingList: change(old.packingList),
    );
  }

  @override
  Future<void> addClothingItem(ClothingItem item) async {
    _items.add(item);
  }

  @override
  Future<void> updateClothingItem(ClothingItem item) async {
    final i = _items.indexWhere((e) => e.id == item.id);
    if (i != -1) _items[i] = item;
  }

  @override
  Future<void> deleteClothingItem(String id) async {
    _items.removeWhere((e) => e.id == id);
  }
}
