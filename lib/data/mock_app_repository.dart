import '../models/clothing_item.dart';
import 'clothing_catalog.dart';
import '../models/outfit.dart';
import '../models/outfit_piece.dart';
import '../models/packing_item.dart';
import '../models/profile.dart';
import '../models/trip.dart';
import 'app_repository.dart';

class MockAppRepository implements AppRepository {
  final List<ClothingItem> _items = ClothingCatalog.createItems();
  final List<Outfit> _outfits = [
    Outfit(id: 'o1', name: 'Clean Casual', pieces: const [OutfitPiece(clothingItemId: 'i1', role: 'top'), OutfitPiece(clothingItemId: 'i6', role: 'bottom'), OutfitPiece(clothingItemId: 'i11', role: 'shoes')], occasion: 'casual', style: 'streetwear', weather: '24آ°C Sunny'),
    Outfit(id: 'o2', name: 'Summer Cargo', pieces: const [OutfitPiece(clothingItemId: 'i3', role: 'top'), OutfitPiece(clothingItemId: 'i7', role: 'bottom'), OutfitPiece(clothingItemId: 'i10', role: 'shoes')], occasion: 'outing', style: 'minimal', weather: '30آ°C Hot'),
    Outfit(id: 'o3', name: 'Cozy Winter', pieces: const [OutfitPiece(clothingItemId: 'i2', role: 'top'), OutfitPiece(clothingItemId: 'i8', role: 'bottom'), OutfitPiece(clothingItemId: 'i75', role: 'outer')], occasion: 'casual', style: 'comfy', weather: '10آ°C Cold'),
    Outfit(id: 'o4', name: 'Smart Autumn', pieces: const [OutfitPiece(clothingItemId: 'i5', role: 'top'), OutfitPiece(clothingItemId: 'i9', role: 'bottom'), OutfitPiece(clothingItemId: 'i13', role: 'accessory')], occasion: 'university', style: 'smart casual', weather: '18آ°C Cloudy'),
    Outfit(id: 'o5', name: 'Gym Day', pieces: const [OutfitPiece(clothingItemId: 'i4', role: 'top'), OutfitPiece(clothingItemId: 'i8', role: 'bottom'), OutfitPiece(clothingItemId: 'i11', role: 'shoes')], occasion: 'gym', style: 'sporty', weather: '22آ°C Clear'),
    Outfit(id: 'o6', name: 'Night Out', pieces: const [OutfitPiece(clothingItemId: 'i2', role: 'top'), OutfitPiece(clothingItemId: 'i6', role: 'bottom'), OutfitPiece(clothingItemId: 'i10', role: 'shoes'), OutfitPiece(clothingItemId: 'i14', role: 'accessory')], occasion: 'night out', style: 'streetwear', weather: '16آ°C Cool'),
  ];

  final List<Trip> trips = [
    const Trip(id: 't1', destination: 'Alexandria', days: 3, activities: ['beach', 'walk'], weather: '26آ°C Sunny'),
    const Trip(id: 't2', destination: 'Cairo', days: 2, activities: ['cafe', 'shopping'], weather: '22آ°C Clear'),
    const Trip(id: 't3', destination: 'Istanbul', days: 5, activities: ['sightseeing', 'dinner'], weather: '12آ°C Rainy'),
  ];

  final Profile _profile = const Profile(id: 'p1', name: 'Yassa', email: 'yassa@example.com', avatarPath: 'assets/images/avatar.png', preferredStyle: 'streetwear', location: 'Aswan');
  final Set<String> _savedOutfitIds = {};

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
  List<PackingItem> generatePackingList(Trip trip) {
    return [
      PackingItem(id: '${trip.id}-tops', name: '${trip.days} tops', category: 'clothes'),
      PackingItem(id: '${trip.id}-bottoms', name: '${(trip.days / 2).ceil()} bottoms', category: 'clothes'),
      PackingItem(id: '${trip.id}-shoes', name: 'Comfortable shoes', category: 'shoes'),
      PackingItem(id: '${trip.id}-charger', name: 'Phone charger', category: 'essentials'),
      PackingItem(id: '${trip.id}-toiletries', name: 'Toiletries', category: 'essentials'),
    ];
  }

  @override
  Profile getProfile() => _profile;

  @override
  void toggleFavoriteItem(String id) {
    final i = _items.indexWhere((e) => e.id == id);
    if (i != -1) _items[i].isFavorite = !_items[i].isFavorite;
  }

  @override
  void saveOutfit(String id) {
    _savedOutfitIds.add(id);
  }

  @override
  void addClothingItem(ClothingItem item) {
    _items.add(item);
  }
}
