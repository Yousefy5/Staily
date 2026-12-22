//Yassa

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

  /// Packing items live in their own table, so the trip id is passed in.
  Map<String, Object?> toMap(String tripId) => {
        'id': id,
        'trip_id': tripId,
        'name': name,
        'category': category,
        'is_checked': isChecked ? 1 : 0,
      };

  factory PackingItem.fromMap(Map<String, Object?> map) => PackingItem(
        id: map['id'] as String,
        name: map['name'] as String,
        category: map['category'] as String,
        isChecked: map['is_checked'] == 1,
      );
}
