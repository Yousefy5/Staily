// Will be replaced by Yassa's models
class ClothingItem {
  final String id;
  final String name;
  final String type;
  final String color;
  final String season;
  final String imagePath;
  bool isFavorite;
  int wearCount;

  ClothingItem({
    required this.id,
    required this.name,
    required this.type,
    required this.color,
    required this.season,
    required this.imagePath,
    this.isFavorite = false,
    this.wearCount = 0,
  });
}
