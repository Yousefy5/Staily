import 'package:flutter/material.dart';
import 'package:staily_app/ui/routes/app_routes.dart';
import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/ui/theme/app_colors.dart';
import 'package:staily_app/ui/widgets/clothing_image.dart';

class ItemDetailsScreen extends StatelessWidget {
  final ClothingItem item;

  const ItemDetailsScreen({super.key, required this.item});

  Widget _row(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.mutedIcon)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Item Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 1,
              child: ClothingImage(
                item.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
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
                color: item.isFavorite ? AppColors.favorite : AppColors.mutedIcon,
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