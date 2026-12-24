import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/data/models/outfit.dart';
import 'package:staily_app/data/models/packing_item.dart';
import 'package:staily_app/data/models/profile.dart';
import 'package:staily_app/data/models/trip.dart';

// SqliteAppRepository is the implementation the app runs with.
abstract class AppRepository {
  List<ClothingItem> getClothingItems();
  List<Outfit> getOutfits({
    String? occasion,
    String? weather,
    String? style,
  });
  List<Outfit> getSavedOutfits();
  List<ClothingItem> getFavoriteItems();
  List<PackingItem> generatePackingList(Trip trip);
  Profile getProfile();
  Future<void> updateProfile(Profile profile);
  Future<void> toggleFavoriteItem(String id);
  Future<void> addOutfit(Outfit outfit);
  Future<void> saveOutfit(String id);
  Future<void> removeSavedOutfit(String id);
  List<Trip> getTrips();
  Future<void> addTrip(Trip trip);
  Future<void> deleteTrip(String id);
  Future<void> setPackingItemChecked(String itemId, bool isChecked);
  Future<void> addPackingItem(String tripId, PackingItem item);
  Future<void> deletePackingItem(String itemId);
  Future<void> addClothingItem(ClothingItem item);
  Future<void> updateClothingItem(ClothingItem item);
  Future<void> deleteClothingItem(String id);
}

class EmptyAppRepository implements AppRepository {
  const EmptyAppRepository();

  @override
  List<ClothingItem> getClothingItems() => const [];

  @override
  List<Outfit> getOutfits({
    String? occasion,
    String? weather,
    String? style,
  }) =>
      const [];

  @override
  List<Outfit> getSavedOutfits() => const [];

  @override
  List<ClothingItem> getFavoriteItems() => const [];

  @override
  List<PackingItem> generatePackingList(Trip trip) => const [];

  @override
  Profile getProfile() => const Profile(
        id: '',
        name: '',
        email: '',
        avatarPath: '',
        preferredStyle: '',
        location: '',
      );

  @override
  Future<void> updateProfile(Profile profile) async {}

  @override
  Future<void> toggleFavoriteItem(String id) async {}

  @override
  Future<void> addOutfit(Outfit outfit) async {}

  @override
  Future<void> saveOutfit(String id) async {}

  @override
  Future<void> removeSavedOutfit(String id) async {}

  @override
  List<Trip> getTrips() => const [];

  @override
  Future<void> addTrip(Trip trip) async {}

  @override
  Future<void> deleteTrip(String id) async {}

  @override
  Future<void> setPackingItemChecked(String itemId, bool isChecked) async {}

  @override
  Future<void> addPackingItem(String tripId, PackingItem item) async {}

  @override
  Future<void> deletePackingItem(String itemId) async {}

  @override
  Future<void> addClothingItem(ClothingItem item) async {}

  @override
  Future<void> updateClothingItem(ClothingItem item) async {}

  @override
  Future<void> deleteClothingItem(String id) async {}
}
