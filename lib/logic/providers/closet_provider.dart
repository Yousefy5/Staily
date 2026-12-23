import 'package:flutter/foundation.dart';

import 'package:staily_app/data/repositories/app_repository.dart';
import 'package:staily_app/data/models/clothing_item.dart';

class ClosetProvider extends ChangeNotifier {
  final AppRepository _repository;

  ClosetProvider({AppRepository? repository})
      : _repository = repository ?? const EmptyAppRepository();

  List<ClothingItem> get items => _repository.getClothingItems();

  List<ClothingItem> get favoriteItems => _repository.getFavoriteItems();

  void toggleFavorite(String id) {
    _repository.toggleFavoriteItem(id);
    notifyListeners();
  }

  void addItem(ClothingItem item) {
    _repository.addClothingItem(item);
    notifyListeners();
  }
}
