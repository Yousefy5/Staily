import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/data/models/outfit.dart';
import 'package:staily_app/data/models/outfit_piece.dart';
import 'package:staily_app/data/models/packing_item.dart';
import 'package:staily_app/data/models/profile.dart';
import 'package:staily_app/data/models/trip.dart';
import 'package:staily_app/data/repositories/app_repository.dart';

class MockAppRepository implements AppRepository {
  final List<ClothingItem> _items = [
    ClothingItem(id: 'i1', name: 'White Oversized Tee', type: 'top', color: 'white', season: 'summer', imagePath: 'assets/images/clothes/boys/shirts/photo_5801111837817378677_x.jpg', brand: 'Zara', material: 'Cotton', fitsWith: ['i6', 'i7', 'i12']),
    ClothingItem(id: 'i2', name: 'Black Oversized Hoodie', type: 'top', color: 'black', season: 'winter', imagePath: 'assets/images/clothes/boys/winter tops/photo_5801111837817378617_y.jpg', brand: 'H&M', material: 'Fleece', fitsWith: ['i6', 'i8']),
    ClothingItem(id: 'i3', name: 'Beige Linen Shirt', type: 'top', color: 'beige', season: 'summer', imagePath: 'assets/images/clothes/boys/shirts/photo_5801111837817378678_y.jpg', brand: 'Mango', material: 'Linen', fitsWith: ['i7', 'i9']),
    ClothingItem(id: 'i4', name: 'Grey Sweatshirt', type: 'top', color: 'grey', season: 'autumn', imagePath: 'assets/images/clothes/boys/shirts/photo_5801111837817378679_y.jpg', brand: 'Nike', material: 'Cotton', fitsWith: ['i6', 'i8']),
    ClothingItem(id: 'i5', name: 'Brown Knit Sweater', type: 'top', color: 'brown', season: 'winter', imagePath: 'assets/images/clothes/boys/winter tops/photo_5801111837817378620_x.jpg', brand: 'Pull&Bear', material: 'Wool', fitsWith: ['i8', 'i9']),
    ClothingItem(id: 'i6', name: 'Black Baggy Jeans', type: 'bottom', color: 'black', season: 'all', imagePath: 'assets/images/clothes/boys/pants/photo_5801111837817378702_y.jpg', brand: 'Levis', material: 'Denim', fitsWith: ['i1', 'i2', 'i4']),
    ClothingItem(id: 'i7', name: 'Beige Cargo Pants', type: 'bottom', color: 'beige', season: 'all', imagePath: 'assets/images/clothes/boys/pants/photo_5801111837817378703_y.jpg', brand: 'Bershka', material: 'Cotton', fitsWith: ['i1', 'i3']),
    ClothingItem(id: 'i8', name: 'Grey Sweatpants', type: 'bottom', color: 'grey', season: 'winter', imagePath: 'assets/images/clothes/boys/pants/photo_5801111837817378704_x.jpg', brand: 'Adidas', material: 'Cotton', fitsWith: ['i2', 'i4', 'i5']),
    ClothingItem(id: 'i9', name: 'Brown Wide Trousers', type: 'bottom', color: 'brown', season: 'autumn', imagePath: 'assets/images/clothes/boys/pants/photo_5801111837817378705_y.jpg', brand: 'Zara', material: 'Cotton', fitsWith: ['i3', 'i5']),
    ClothingItem(id: 'i10', name: 'Black Suede Clogs', type: 'shoes', color: 'black', season: 'all', imagePath: 'assets/images/clothes/boys/shoes/photo_5800838420199314872_y.jpg', brand: 'Al Nasser', material: 'Suede', fitsWith: ['i6', 'i7']),
    ClothingItem(id: 'i11', name: 'White Sneakers', type: 'shoes', color: 'white', season: 'all', imagePath: 'assets/images/clothes/boys/shoes/photo_5800838420199314873_y.jpg', brand: 'Nike', material: 'Leather', fitsWith: ['i1', 'i6', 'i7']),
    ClothingItem(id: 'i12', name: 'Black Cap', type: 'accessory', color: 'black', season: 'summer', imagePath: 'assets/images/clothes/boys/accessories/photo_5801111837817378644_x.jpg', brand: 'Nike', material: 'Cotton', fitsWith: ['i1']),
    ClothingItem(id: 'i13', name: 'Silver Watch', type: 'accessory', color: 'silver', season: 'all', imagePath: 'assets/images/clothes/boys/accessories/photo_5801111837817378645_x.jpg', brand: 'Casio', material: 'Steel', fitsWith: ['i3', 'i5']),
    ClothingItem(id: 'i14', name: 'Black Belt', type: 'accessory', color: 'black', season: 'all', imagePath: 'assets/images/clothes/boys/accessories/photo_5801111837817378646_y.jpg', brand: 'Local', material: 'Leather', fitsWith: ['i6', 'i7']),
    ClothingItem(id: 'i15', name: 'Black Puffer Jacket', type: 'outer', color: 'black', season: 'winter', imagePath: 'assets/images/clothes/boys/shirts/photo_5801111837817378680_y.jpg', brand: 'Zara', material: 'Nylon', fitsWith: ['i2', 'i6']),
    ClothingItem(id: 'i16', name: 'Beige Trench Coat', type: 'outer', color: 'beige', season: 'autumn', imagePath: 'assets/images/clothes/boys/shirts/photo_5801111837817378681_x.jpg', brand: 'Mango', material: 'Cotton', fitsWith: ['i4', 'i9']),
  ];
  final List<Outfit> _outfits = [
    Outfit(id: 'o1', name: 'Clean Casual', pieces: const [OutfitPiece(clothingItemId: 'i1', role: 'top'), OutfitPiece(clothingItemId: 'i6', role: 'bottom'), OutfitPiece(clothingItemId: 'i11', role: 'shoes')], occasion: 'casual', style: 'streetwear', weather: '24آ°C Sunny'),
    Outfit(id: 'o2', name: 'Summer Cargo', pieces: const [OutfitPiece(clothingItemId: 'i3', role: 'top'), OutfitPiece(clothingItemId: 'i7', role: 'bottom'), OutfitPiece(clothingItemId: 'i10', role: 'shoes')], occasion: 'outing', style: 'minimal', weather: '30آ°C Hot'),
    Outfit(id: 'o3', name: 'Cozy Winter', pieces: const [OutfitPiece(clothingItemId: 'i2', role: 'top'), OutfitPiece(clothingItemId: 'i8', role: 'bottom'), OutfitPiece(clothingItemId: 'i15', role: 'outer')], occasion: 'casual', style: 'comfy', weather: '10آ°C Cold'),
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
  void removeSavedOutfit(String id) {
    _savedOutfitIds.remove(id);
  }

  @override
  void addClothingItem(ClothingItem item) {
    _items.add(item);
  }
}
