// Will be replaced by Yassa's models

class PackingItem {
  final String id;
  final String name;
  final String category;
  bool isChecked;

  PackingItem({
    required this.id,
    required this.name,
    required this.category,
    this.isChecked = false,
  });
}
