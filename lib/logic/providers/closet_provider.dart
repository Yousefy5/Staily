import 'package:flutter/foundation.dart';

import 'package:staily_app/data/repositories/app_repository.dart';
import 'package:staily_app/data/models/clothing_item.dart';

/// Writes throw on failure, so the screen can show a message.
class ClosetProvider extends ChangeNotifier {
  final AppRepository _repository;

  ClosetProvider({AppRepository? repository})
      : _repository = repository ?? const EmptyAppRepository();

  List<ClothingItem> get items => _repository.getClothingItems();

  List<ClothingItem> get favoriteItems => _repository.getFavoriteItems();

  ClothingItem? itemById(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Matches [query] against name, brand, color and material.
  List<ClothingItem> search({
    String query = '',
    String? type,
    String? season,
  }) {
    final text = query.trim().toLowerCase();
    return items.where((i) {
      if (type != null && i.type != type) return false;
      if (season != null && i.season != season && i.season != 'all') {
        return false;
      }
      return text.isEmpty ||
          [i.name, i.brand, i.color, i.material]
              .any((value) => value.toLowerCase().contains(text));
    }).toList();
  }

  Future<void> toggleFavorite(String id) async {
    await _repository.toggleFavoriteItem(id);
    notifyListeners();
  }

  Future<void> addItem(ClothingItem item) async {
    await _repository.addClothingItem(item);
    notifyListeners();
  }

  Future<void> updateItem(ClothingItem item) async {
    await _repository.updateClothingItem(item);
    notifyListeners();
  }

  Future<void> deleteItem(String id) async {
    await _repository.deleteClothingItem(id);
    notifyListeners();
  }
}
