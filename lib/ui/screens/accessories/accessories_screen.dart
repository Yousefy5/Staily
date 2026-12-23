import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/data/models/outfit.dart';
import 'package:staily_app/logic/providers/closet_provider.dart';
import 'package:staily_app/ui/routes/app_routes.dart';
import 'package:staily_app/ui/widgets/clothing_image.dart';

const _accessoryTypes = {
  'accessory', 'accessories', 'belt', 'watch', 'sunglasses', 'scarf',
  'hat', 'bag', 'jewelry',
};
const _neutralColors = {
  'black', 'white', 'gray', 'grey', 'beige', 'brown', 'navy', 'tan',
  'silver', 'gold',
};

class AccessoriesScreen extends StatelessWidget {
  final Outfit outfit;

  const AccessoriesScreen({super.key, required this.outfit});

  bool _matches(ClothingItem acc, List<String> outfitColors) {
    final c = acc.color.toLowerCase();
    return _neutralColors.contains(c) || outfitColors.contains(c);
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watch<ClosetProvider>().items;
    final outfitColors = outfit.pieces
        .expand((p) => all.where((i) => i.id == p.clothingItemId))
        .map((i) => i.color.toLowerCase())
        .toList();
    final accessories = all
        .where((i) => _accessoryTypes.contains(i.type.toLowerCase()))
        .where((i) => _matches(i, outfitColors))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Accessories')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            outfit.name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text('Accessories that go with this ${outfit.style} outfit'),
          const SizedBox(height: 16),
          if (accessories.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: Text('No matching accessories yet')),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: accessories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, i) {
                final a = accessories[i];
                return GestureDetector(
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.itemDetails,
                    arguments: a,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: double.infinity,
                            child: ClothingImage(
                              a.imagePath,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                                child: const Icon(Icons.watch, size: 40),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(a.name,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}