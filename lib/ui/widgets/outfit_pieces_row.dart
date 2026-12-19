import 'package:flutter/material.dart';

import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/ui/theme/app_spacing.dart';
import 'package:staily_app/ui/widgets/outfit_piece_tile.dart';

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
