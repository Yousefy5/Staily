import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/data/models/outfit.dart';
import 'package:staily_app/data/models/outfit_piece.dart';
import 'package:staily_app/data/repositories/app_repository.dart';

class OutfitProvider extends ChangeNotifier {
  final AppRepository _repository;
  Outfit? _currentOutfit;
  int _generatedCount = 0;
  final Random _random = Random();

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
      return qualified.length >= 3 ? qualified : candidates;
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

    bool isSameAsLastPair((ClothingItem, ClothingItem) pair) {
      final last = _currentOutfit;
      if (last == null) return false;
      String? topId;
      String? bottomId;
      for (final piece in last.pieces) {
        if (piece.role == 'top') topId = piece.clothingItemId;
        if (piece.role == 'bottom') bottomId = piece.clothingItemId;
      }
      return topId == pair.$1.id && bottomId == pair.$2.id;
    }

    var pickedPair = bestPairs[_random.nextInt(bestPairs.length)];
    if (bestPairs.length > 1 && isSameAsLastPair(pickedPair)) {
      pickedPair = bestPairs[_random.nextInt(bestPairs.length)];
    }
    final (selectedTop, selectedBottom) = pickedPair;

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

  static const _sportyWords = [
    'sport',
    'gym',
    'track',
    'tracksuit',
    'jersey',
    'hoodie',
    'sweatshirt',
    'sweatpants',
    'joggers',
    'sneakers',
    'trainers',
    'running',
    'training',
    'shorts',
    'leggings',
    'nike',
    'adidas',
    'puma',
    'reebok',
  ];

  static const _formalWords = [
    'shirt',
    'blouse',
    'trousers',
    'chinos',
    'blazer',
    'suit',
    'jacket',
    'coat',
    'loafer',
    'oxford',
    'derby',
    'heels',
    'formal',
    'linen',
    'leather',
    'suede',
    'polo',
  ];

  static const _casualWords = [
    'tee',
    't-shirt',
    'top',
    'polo',
    'jeans',
    'denim',
    'cargo',
    'hoodie',
    'sweatshirt',
    'sweater',
    'cardigan',
    'knit',
    'shorts',
    'skirt',
    'sneakers',
    'cap',
  ];

  static const _comfyWords = [
    'hoodie',
    'sweatshirt',
    'sweatpants',
    'joggers',
    'oversized',
    'baggy',
    'wide',
    'knit',
    'fleece',
    'soft',
    'loose',
  ];

  static const _streetwearWords = [
    'baggy',
    'oversized',
    'wide',
    'cargo',
    'denim',
  ];

  static const _minimalColors = {
    'white',
    'black',
    'grey',
    'beige',
  };

  String _searchText(ClothingItem item) =>
      '${item.name} ${item.material} ${item.brand} ${item.color}'.toLowerCase();

  bool _hasAnyKeyword(String text, List<String> words) {
    for (final word in words) {
      if (RegExp(r'\b' + RegExp.escape(word)).hasMatch(text)) {
        return true;
      }
    }
    return false;
  }

  int _scoreByKeywords(
    String text,
    List<String> preferred,
    List<String> opposite,
  ) {
    if (_hasAnyKeyword(text, preferred)) return 3;
    if (_hasAnyKeyword(text, opposite)) return 0;
    return 1;
  }

  int _scoreForOccasion(ClothingItem item, String occasion) {
    final target = occasion.trim().toLowerCase();
    final text = _searchText(item);

    switch (target) {
      case 'gym':
        return _scoreByKeywords(text, _sportyWords, _formalWords);
      case 'outing':
      case 'night out':
        return _scoreByKeywords(text, _formalWords, _sportyWords);
      case 'casual':
      case 'university':
        return _scoreByKeywords(text, _casualWords, _formalWords);
      default:
        return 1;
    }
  }

  int _scoreForStyle(ClothingItem item, String style) {
    final target = style.trim().toLowerCase();
    final text = _searchText(item);

    switch (target) {
      case 'streetwear':
        return _scoreByKeywords(text, _streetwearWords, _formalWords);
      case 'minimal':
        final color = item.color.trim().toLowerCase();
        return _minimalColors.contains(color) ? 3 : 1;
      case 'comfy':
        return _scoreByKeywords(text, _comfyWords, _formalWords);
      case 'smart casual':
        return _scoreByKeywords(text, _formalWords, _sportyWords);
      case 'sporty':
        return _scoreByKeywords(text, _sportyWords, _formalWords);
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
    if (value.contains('winter') ||
        value.contains('cold') ||
        value.contains('snow')) {
      return 'winter';
    }
    if (value.contains('autumn') ||
        value.contains('fall') ||
        value.contains('cool') ||
        value.contains('cloudy') ||
        value.contains('fog') ||
        value.contains('rain') ||
        value.contains('shower') ||
        value.contains('thunderstorm')) {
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
    return bestCandidates[_random.nextInt(bestCandidates.length)];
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
