import 'package:flutter/material.dart';

import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/ui/theme/app_radius.dart';
import 'package:staily_app/ui/theme/app_spacing.dart';
import 'package:staily_app/ui/widgets/clothing_image.dart';
import 'package:staily_app/ui/widgets/outfit_helpers.dart';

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
              child: ClothingImage(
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
