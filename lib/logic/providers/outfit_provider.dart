import 'package:flutter/foundation.dart';

import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/data/models/outfit.dart';
import 'package:staily_app/data/models/outfit_piece.dart';
import 'package:staily_app/data/repositories/app_repository.dart';

class OutfitProvider extends ChangeNotifier {
  final AppRepository _repository;
  Outfit? _currentOutfit;
  int _generatedCount = 0;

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

  /// Composes a new unsaved outfit from the user's closet items.
  ///
  /// Requires at least one top and one bottom. Adds shoes when available and
  /// an accessory only when [includeAccessory] is true. [occasion] and [style]
  /// are kept as labels because [ClothingItem] has no fields to filter by them.
  Outfit composeOutfit({
    required String occasion,
    required String style,
    String? weather,
    bool includeAccessory = false,
  }) {
    final items = _repository.getClothingItems();
    List<ClothingItem> byType(String type) =>
        items.where((i) => i.type.trim().toLowerCase() == type).toList();

    final tops = byType('top');
    final bottoms = byType('bottom');
    if (tops.isEmpty && bottoms.isEmpty) {
      throw StateError(
        'Add at least one top and one bottom to your closet to generate an outfit.',
      );
    }
    if (tops.isEmpty) {
      throw StateError(
        'Add at least one top to your closet to generate an outfit.',
      );
    }
    if (bottoms.isEmpty) {
      throw StateError(
        'Add at least one bottom to your closet to generate an outfit.',
      );
    }

    final targetSeason = _seasonForWeather(weather);
    List<ClothingItem> seasonPool(List<ClothingItem> candidates) {
      if (targetSeason == null || candidates.isEmpty) return candidates;
      final matched =
          candidates.where((i) => _matchesSeason(i, targetSeason)).toList();
      return matched.isNotEmpty ? matched : candidates;
    }

    final topPool = seasonPool(tops);
    final bottomPool = seasonPool(bottoms);

    var selectedTop = topPool.first;
    var selectedBottom = bottomPool.first;
    var foundCompatiblePair = false;
    for (final top in topPool) {
      for (final bottom in bottomPool) {
        if (_isCompatible(top, bottom)) {
          selectedTop = top;
          selectedBottom = bottom;
          foundCompatiblePair = true;
          break;
        }
      }
      if (foundCompatiblePair) break;
    }

    final selected = <ClothingItem>[selectedTop, selectedBottom];
    final shoes = _pickBestMatch(seasonPool(byType('shoes')), selected);
    if (shoes != null) {
      selected.add(shoes);
    }

    ClothingItem? accessory;
    if (includeAccessory) {
      accessory = _pickBestMatch(seasonPool(byType('accessory')), selected);
      if (accessory != null) {
        selected.add(accessory);
      }
    }

    final pieces = <OutfitPiece>[
      OutfitPiece(clothingItemId: selectedTop.id, role: 'top'),
      OutfitPiece(clothingItemId: selectedBottom.id, role: 'bottom'),
      if (shoes != null) OutfitPiece(clothingItemId: shoes.id, role: 'shoes'),
      if (accessory != null)
        OutfitPiece(clothingItemId: accessory.id, role: 'accessory'),
    ];

    final label = '${_capitalize(style)} ${_capitalize(occasion)}'.trim();
    final outfit = Outfit(
      id: 'generated-${DateTime.now().microsecondsSinceEpoch}-${++_generatedCount}',
      userId: selectedTop.userId,
      name: label.isEmpty ? 'Generated Outfit' : label,
      pieces: pieces,
      occasion: occasion,
      style: style,
      weather: weather?.trim() ?? '',
    );

    _currentOutfit = outfit;
    notifyListeners();
    return outfit;
  }

  String? _seasonForWeather(String? weather) {
    final value = weather?.trim().toLowerCase() ?? '';
    if (value.isEmpty) return null;
    if (value.contains('summer') ||
        value.contains('sunny') ||
        value.contains('hot') ||
        value.contains('clear')) {
      return 'summer';
    }
    if (value.contains('winter') || value.contains('cold')) {
      return 'winter';
    }
    if (value.contains('autumn') ||
        value.contains('fall') ||
        value.contains('cool') ||
        value.contains('cloudy') ||
        value.contains('rain')) {
      return 'autumn';
    }
    if (value.contains('spring')) {
      return 'spring';
    }
    return null;
  }

  bool _matchesSeason(ClothingItem item, String season) {
    final itemSeason = item.season.trim().toLowerCase();
    return itemSeason == season || itemSeason == 'all';
  }

  bool _isCompatible(ClothingItem a, ClothingItem b) =>
      a.fitsWith.contains(b.id) || b.fitsWith.contains(a.id);

  ClothingItem? _pickBestMatch(
    List<ClothingItem> candidates,
    List<ClothingItem> selected,
  ) {
    if (candidates.isEmpty) return null;
    var best = candidates.first;
    var bestScore = _compatibilityScore(best, selected);
    for (final candidate in candidates.skip(1)) {
      final score = _compatibilityScore(candidate, selected);
      if (score > bestScore) {
        best = candidate;
        bestScore = score;
      }
    }
    return best;
  }

  int _compatibilityScore(
    ClothingItem candidate,
    List<ClothingItem> selected,
  ) {
    var score = 0;
    for (final item in selected) {
      if (_isCompatible(candidate, item)) score++;
    }
    return score;
  }

  String _capitalize(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '';
    return trimmed[0].toUpperCase() + trimmed.substring(1);
  }
}
