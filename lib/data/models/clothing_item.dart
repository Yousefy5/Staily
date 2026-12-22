import 'dart:convert';

//Yassa
class ClothingItem {
  final String id;
  final String userId;
  final String name;
  final String type;
  final String color;
  final String season;
  final String imagePath;
  final String brand;
  final String material;
  final List<String> fitsWith;
  bool isFavorite;
  int wearCount;

  ClothingItem({
    required this.id,
    this.userId = '',
    required this.name,
    required this.type,
    required this.color,
    required this.season,
    required this.imagePath,
    this.brand = '',
    this.material = '',
    this.fitsWith = const [],
    this.isFavorite = false,
    this.wearCount = 0,
  });

  /// SQLite has no bool or list types: bools are 0/1, lists are JSON text.
  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'type': type,
        'color': color,
        'season': season,
        'image_path': imagePath,
        'brand': brand,
        'material': material,
        'fits_with': jsonEncode(fitsWith),
        'is_favorite': isFavorite ? 1 : 0,
        'wear_count': wearCount,
      };

  factory ClothingItem.fromMap(Map<String, Object?> map) => ClothingItem(
        id: map['id'] as String,
        userId: map['user_id'] as String? ?? '',
        name: map['name'] as String,
        type: map['type'] as String,
        color: map['color'] as String,
        season: map['season'] as String,
        imagePath: map['image_path'] as String,
        brand: map['brand'] as String? ?? '',
        material: map['material'] as String? ?? '',
        fitsWith: List<String>.from(
          jsonDecode(map['fits_with'] as String? ?? '[]') as List,
        ),
        isFavorite: map['is_favorite'] == 1,
        wearCount: map['wear_count'] as int? ?? 0,
      );
}
