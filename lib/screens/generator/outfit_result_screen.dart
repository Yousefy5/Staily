import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/outfit.dart';
import '../../providers/outfit_provider.dart';

class OutfitResultScreen extends StatelessWidget {
  final Outfit outfit;

  const OutfitResultScreen({super.key, required this.outfit});

  @override
  Widget build(BuildContext context) {
    final items = context.read<AppRepository>().getClothingItems();
    String nameOf(String id) {
      for (final i in items) {
        if (i.id == id) return i.name;
      }
      return id;
    }

    return Scaffold(
      appBar: AppBar(title: Text(outfit.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('${outfit.occasion} · ${outfit.style} · ${outfit.weather}'),
          const SizedBox(height: 16),
          for (final p in outfit.pieces)
            ListTile(
              leading: const Icon(Icons.checkroom),
              title: Text(nameOf(p.clothingItemId)),
              subtitle: Text(p.role),
            ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<OutfitProvider>().saveOutfit(outfit.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Outfit saved')),
              );
            },
            child: const Text('Save outfit'),
          ),
        ],
      ),
    );
  }
}