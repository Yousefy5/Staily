//Yassa
class ClothingItem {
  final String id;
  final String name;
  final String type;
  final String color;
  final String season;
  final String imagePath;
  final String gender;
  final String brand;
  final String material;
  final List<String> fitsWith;
  bool isFavorite;
  int wearCount;

  ClothingItem({
    required this.id,
    required this.name,
    required this.type,
    required this.color,
    required this.season,
    required this.imagePath,
    this.gender = 'unisex',
    this.brand = '',
    this.material = '',
    this.fitsWith = const [],
    this.isFavorite = false,
    this.wearCount = 0,
  });
}