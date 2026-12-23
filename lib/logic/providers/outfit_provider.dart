import 'package:flutter/foundation.dart';

import 'package:staily_app/data/repositories/app_repository.dart';
import 'package:staily_app/data/models/outfit.dart';

class OutfitProvider extends ChangeNotifier {
  final AppRepository _repository;
  Outfit? _currentOutfit;

  OutfitProvider({AppRepository? repository})
      : _repository = repository ?? const EmptyAppRepository();

  List<Outfit> get savedOutfits => _repository.getSavedOutfits();

  Outfit? get currentOutfit => _currentOutfit;

  Future<void> saveOutfit(String id) async {
    await _repository.saveOutfit(id);
    notifyListeners();
  }

  Future<void> removeSavedOutfit(String id) async {
    await _repository.removeSavedOutfit(id);
    notifyListeners();
  }

  Outfit generateOutfit({
    String? occasion,
    String? weather,
    String? style,
  }) {
    final outfits = _repository.getOutfits(
      occasion: occasion,
      weather: weather,
      style: style,
    );
    if (outfits.isEmpty) {
      throw StateError('No outfits match the requested filters.');
    }

    final outfit = outfits.first;
    _currentOutfit = outfit;
    notifyListeners();
    return outfit;
  }
}
