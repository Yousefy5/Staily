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

  Future<void> addOutfit(Outfit outfit) async {
    await _repository.addOutfit(outfit);
    notifyListeners();
  }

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

    int itemScore(ClothingItem item) =>
        _scoreForOccasion(item, occasion) + _scoreForStyle(item, style);

    List<ClothingItem> scorePool(List<ClothingItem> candidates) {
      if (candidates.isEmpty) return candidates;
      final qualified = candidates.where((i) => itemScore(i) >= 3).toList();
      return qualified.isNotEmpty ? qualified : candidates;
    }

    final topPool = scorePool(seasonPool(tops));
    final bottomPool = scorePool(seasonPool(bottoms));

    final compatiblePairs = <(ClothingItem, ClothingItem)>[];
    final allPairs = <(ClothingItem, ClothingItem)>[];
    for (final top in topPool) {
      for (final bottom in bottomPool) {
        final pair = (top, bottom);
        allPairs.add(pair);
        if (_isCompatible(top, bottom)) {
          compatiblePairs.add(pair);
        }
      }
    }

    final pairCandidates =
        compatiblePairs.isNotEmpty ? compatiblePairs : allPairs;
    var bestPairScore = -1;
    final bestPairs = <(ClothingItem, ClothingItem)>[];
    for (final pair in pairCandidates) {
      final score = itemScore(pair.$1) + itemScore(pair.$2);
      if (score > bestPairScore) {
        bestPairScore = score;
        bestPairs
          ..clear()
          ..add(pair);
      } else if (score == bestPairScore) {
        bestPairs.add(pair);
      }
    }

    final (selectedTop, selectedBottom) =
        bestPairs[_generatedCount % bestPairs.length];

    final selected = <ClothingItem>[selectedTop, selectedBottom];
    final shoes = _pickBestMatch(
      scorePool(seasonPool(byType('shoes'))),
      selected,
      itemScore,
    );
    if (shoes != null) {
      selected.add(shoes);
    }

    ClothingItem? accessory;
    if (includeAccessory) {
      accessory = _pickBestMatch(
        scorePool(seasonPool(byType('accessory'))),
        selected,
        itemScore,
      );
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

  int _scoreForOccasion(ClothingItem item, String occasion) {
    final target = occasion.trim().toLowerCase();
    final name = item.name.trim().toLowerCase();
    final type = item.type.trim().toLowerCase();
    final color = item.color.trim().toLowerCase();
    final material = item.material.trim().toLowerCase();
    final brand = item.brand.trim().toLowerCase();

    switch (target) {
      case 'formal':
        if (name.contains('hoodie') ||
            name.contains('sweatpants') ||
            name.contains('sweatshirt') ||
            name.contains('tee')) {
          return 0;
        }
        if (material == 'linen' ||
            material == 'leather' ||
            name.contains('shirt') ||
            name.contains('trousers') ||
            name.contains('blazer')) {
          return 3;
        }
        if (const {
          'black',
          'grey',
          'beige',
          'brown',
          'white',
          'navy',
        }.contains(color)) {
          return 1;
        }
        return 0;
      case 'casual':
        if (name.contains('tee') ||
            name.contains('hoodie') ||
            name.contains('sweatshirt') ||
            name.contains('jeans') ||
            name.contains('cargo') ||
            name.contains('sneakers')) {
          return 3;
        }
        return 1;
      case 'sport':
        if (name.contains('sweatpants') ||
            name.contains('sweatshirt') ||
            name.contains('sneakers') ||
            brand == 'nike' ||
            brand == 'adidas') {
          return 3;
        }
        if (material == 'linen' || material == 'leather') {
          return 0;
        }
        return 1;
      case 'party':
        if (color == 'black' || color == 'white' || type == 'shoes') {
          return 2;
        }
        return 1;
      default:
        return 1;
    }
  }

  int _scoreForStyle(ClothingItem item, String style) {
    final target = style.trim().toLowerCase();
    final name = item.name.trim().toLowerCase();
    final material = item.material.trim().toLowerCase();

    switch (target) {
      case 'streetwear':
        if (name.contains('oversized') ||
            name.contains('baggy') ||
            name.contains('wide')) {
          return 3;
        }
        if (name.contains('jeans') || name.contains('cargo')) {
          return 2;
        }
        return 1;
      case 'classic':
        if (name.contains('shirt') ||
            name.contains('trousers') ||
            material == 'leather') {
          return 3;
        }
        return 1;
      case 'sporty':
        return _scoreForOccasion(item, 'sport');
      default:
        return 1;
    }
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
    int Function(ClothingItem) styleScore,
  ) {
    if (candidates.isEmpty) return null;
    var bestCompatibility = -1;
    var bestStyleScore = -1;
    final bestCandidates = <ClothingItem>[];
    for (final candidate in candidates) {
      final compatibility = _compatibilityScore(candidate, selected);
      final score = styleScore(candidate);
      if (compatibility > bestCompatibility ||
          (compatibility == bestCompatibility && score > bestStyleScore)) {
        bestCompatibility = compatibility;
        bestStyleScore = score;
        bestCandidates
          ..clear()
          ..add(candidate);
      } else if (compatibility == bestCompatibility &&
          score == bestStyleScore) {
        bestCandidates.add(candidate);
      }
    }
    return bestCandidates[_generatedCount % bestCandidates.length];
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
