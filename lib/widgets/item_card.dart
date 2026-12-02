import 'package:flutter/material.dart';

import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

class ItemCard extends StatelessWidget {
  final String name;
  final String type;
  final Widget? image;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback? onHeartTap;

  const ItemCard({
    super.key,
    required this.name,
    required this.type,
    required this.onTap,
    this.image,
    this.isFavorite = false,
    this.onHeartTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: image ??
                  ColoredBox(
                    color: colors.surfaceContainerHighest,
                    child: Center(
                      child: Icon(
                        Icons.checkroom,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: theme.textTheme.titleMedium),
                        Text(type, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  if (onHeartTap != null)
                    IconButton(
                      onPressed: onHeartTap,
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
