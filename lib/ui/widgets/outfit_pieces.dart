import 'package:flutter/material.dart';

import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/data/models/outfit.dart';
import 'package:staily_app/ui/theme/app_radius.dart';
import 'package:staily_app/ui/theme/app_spacing.dart';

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

/// One beige tile: the item's image, or an outline icon if no image exists.
class OutfitPieceTile extends StatelessWidget {
  final ClothingItem item;
  final bool showLabel;
  final double aspectRatio;

  const OutfitPieceTile({
    super.key,
    required this.item,
    this.showLabel = false,
    this.aspectRatio = 1,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final fallback = Center(
      child: Icon(
        OutfitHelpers.iconFor(item.type),
        color: colors.onSurfaceVariant,
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: aspectRatio,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.r12),
            child: ColoredBox(
              color: colors.surfaceContainerHighest,
              child: Image.asset(
                item.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => fallback,
              ),
            ),
          ),
        ),
        if (showLabel) ...[
          const SizedBox(height: AppSpacing.s4),
          Text(
            item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall,
          ),
        ],
      ],
    );
  }
}

/// A row of [slots] equal-width tiles (empty slots stay blank).
class OutfitPiecesRow extends StatelessWidget {
  final List<ClothingItem> items;
  final int slots;
  final bool showLabels;
  final double aspectRatio;

  const OutfitPiecesRow({
    super.key,
    required this.items,
    this.slots = 3,
    this.showLabels = false,
    this.aspectRatio = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < slots; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: i < items.length
                ? OutfitPieceTile(
                    item: items[i],
                    showLabel: showLabels,
                    aspectRatio: aspectRatio,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ],
    );
  }
}
