import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/logic/providers/closet_provider.dart';
import 'package:staily_app/ui/widgets/item_actions.dart';
import 'package:staily_app/ui/widgets/item_image.dart';
import 'package:staily_app/ui/routes/app_routes.dart';
import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/ui/theme/app_colors.dart';

class ItemDetailsScreen extends StatelessWidget {
  final ClothingItem item;

  const ItemDetailsScreen({super.key, required this.item});

  Widget _row(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.mutedIcon)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The stored version, so edits show up as soon as they are saved.
    final item = context.watch<ClosetProvider>().itemById(this.item.id);
    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Item Details')),
        body: const Center(child: Text('This item is no longer available.')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Item Details'),
        actions: [
          IconButton(
            tooltip: 'Edit item',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.addItem,
              arguments: item,
            ),
          ),
          IconButton(
            tooltip: 'Delete item',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final navigator = Navigator.of(context);
              final route = ModalRoute.of(context)!;
              if (await confirmAndDeleteItem(context, item) && route.isActive) {
                navigator.removeRoute(route);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 1,
              child: ItemImage(
                item.imagePath,
                fallback: Container(
                  color: AppColors.imagePlaceholder,
                  child: const Icon(Icons.checkroom, size: 64),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  item.name,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
              Icon(
                item.isFavorite ? Icons.favorite : Icons.favorite_border,
                color:
                    item.isFavorite ? AppColors.favorite : AppColors.mutedIcon,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _row('Type', item.type),
          _row('Color', item.color),
          _row('Season', item.season),
          _row('Brand', item.brand),
          _row('Material', item.material),
          _row('Worn', '${item.wearCount} times'),
          const SizedBox(height: 24),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Style this item'),
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.styleItem,
                arguments: item,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
