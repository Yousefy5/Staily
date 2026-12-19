import 'package:flutter/material.dart';

import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/data/models/outfit.dart';

/// Small helpers shared by the Home and Saved screens.
abstract class OutfitHelpers {
  /// Maps the outfit's pieces to the closet items they point to.
  static List<ClothingItem> resolvePieces(
    Outfit outfit,
    List<ClothingItem> closet,
  ) {
    final byId = {for (final item in closet) item.id: item};
    final result = <ClothingItem>[];
    for (final piece in outfit.pieces) {
      final item = byId[piece.clothingItemId];
      if (item != null) result.add(item);
    }
    return result;
  }

  static bool isAccessory(ClothingItem item) =>
      item.type.toLowerCase() == 'accessory';

  /// "smart casual" -> "Smart Casual".
  static String titleCase(String value) {
    return value
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  /// "24°C Sunny" -> "24°C" (as in the design). Other text is kept as is.
  static String shortWeather(String weather) {
    final value = weather.trim();
    if (!value.contains('°')) return value;
    return value.split(RegExp(r'\s+')).first;
  }

  /// First specific season found on the pieces (ignores "all" / "all season").
  static String? season(List<ClothingItem> items) {
    for (final item in items) {
      final value = item.season.trim();
      final lower = value.toLowerCase();
      if (value.isNotEmpty && lower != 'all' && lower != 'all season') {
        return titleCase(value);
      }
    }
    return null;
  }

  static IconData iconFor(String type) {
    switch (type.toLowerCase()) {
      case 'bottom':
        return Icons.dry_cleaning_outlined;
      case 'shoes':
        return Icons.directions_walk_outlined;
      case 'accessory':
        return Icons.watch_outlined;
      default:
        return Icons.checkroom_outlined;
    }
  }
}
