import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/app_repository.dart';
import '../../models/clothing_item.dart';
import '../../models/outfit.dart';
import '../../providers/outfit_provider.dart';

class OutfitResultScreen extends StatelessWidget {
  final Outfit outfit;

  const OutfitResultScreen({super.key, required this.outfit});

  @override
  Widget build(BuildContext context) {
    final items = context.read<AppRepository>().getClothingItems();
    ClothingItem? itemOf(String id) {
      for (final i in items) {
        if (i.id == id) return i;
      }
      return null;
    }

    Widget imageOf(ClothingItem? item) {
      const fallback = Icon(Icons.checkroom, size: 32);
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 72,
          height: 72,
          child: item == null
              ? const Center(child: fallback)
              : Image.asset(
                  item.imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(child: fallback),
                ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(outfit.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () async {
              final pieceNames = outfit.pieces
                  .map(
                    (piece) =>
                        itemOf(piece.clothingItemId)?.name ??
                        piece.clothingItemId,
                  )
                  .join('، ');
              final message = 'إطلالتي اليوم: $pieceNames';

              try {
                await SharePlus.instance.share(
                  ShareParams(text: message, subject: 'إطلالتي'),
                );
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تعذّرت مشاركة الإطلالة')),
                  );
                }
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('${outfit.occasion} · ${outfit.style} · ${outfit.weather}'),
          const SizedBox(height: 16),
          for (final p in outfit.pieces)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  imageOf(itemOf(p.clothingItemId)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          itemOf(p.clothingItemId)?.name ?? p.clothingItemId,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(p.role),
                      ],
                    ),
                  ),
                ],
              ),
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
