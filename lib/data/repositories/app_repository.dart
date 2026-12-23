import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/data/models/outfit.dart';
import 'package:staily_app/data/models/packing_item.dart';
import 'package:staily_app/data/models/profile.dart';
import 'package:staily_app/data/models/trip.dart';

// Will be replaced by Yassa's repository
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
  void toggleFavoriteItem(String id);
  void saveOutfit(String id);
  void removeSavedOutfit(String id);
  void addClothingItem(ClothingItem item);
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
  void toggleFavoriteItem(String id) {}

  @override
  void saveOutfit(String id) {}

  @override
  void removeSavedOutfit(String id) {}

  @override
  void addClothingItem(ClothingItem item) {}
}
