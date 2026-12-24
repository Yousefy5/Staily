import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:staily_app/data/repositories/app_repository.dart';
import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/data/models/outfit.dart';
import 'package:staily_app/logic/providers/outfit_provider.dart';
import 'package:staily_app/logic/services/error_handler.dart';
import 'package:staily_app/ui/widgets/item_image.dart';

class OutfitResultScreen extends StatelessWidget {
  final Outfit outfit;
  final GlobalKey _outfitPiecesKey = GlobalKey();

  OutfitResultScreen({super.key, required this.outfit});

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
              : ItemImage(
                  item.imagePath,
                  fallback: const Center(child: fallback),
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
                  .join(', ');
              final message = 'My outfit: $pieceNames';

              try {
                XFile? file;
                try {
                  final boundary = _outfitPiecesKey.currentContext!
                      .findRenderObject()! as RenderRepaintBoundary;
                  final image = await boundary.toImage(pixelRatio: 3.0);
                  try {
                    final byteData = await image.toByteData(
                      format: ui.ImageByteFormat.png,
                    );
                    if (byteData == null) {
                      throw StateError('Unable to encode outfit image.');
                    }
                    final bytes = byteData.buffer.asUint8List(
                      byteData.offsetInBytes,
                      byteData.lengthInBytes,
                    );
                    file = XFile.fromData(
                      bytes,
                      mimeType: 'image/png',
                      name: 'outfit.png',
                    );
                  } finally {
                    image.dispose();
                  }
                } catch (_) {
                  file = null;
                }

                await SharePlus.instance.share(
                  ShareParams(
                    text: message,
                    subject: 'My outfit',
                    files: file == null ? null : [file],
                  ),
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
          RepaintBoundary(
            key: _outfitPiecesKey,
            child: Column(
              children: [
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
                                itemOf(p.clothingItemId)?.name ??
                                    p.clothingItemId,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(p.role),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final repository = context.read<AppRepository>();
              final provider = context.read<OutfitProvider>();
              var failed = false;
              await runSafely(
                () async {
                  final exists =
                      repository.getOutfits().any((o) => o.id == outfit.id);
                  if (!exists) {
                    outfit.isSaved = true;
                    await provider.addOutfit(outfit);
                  } else {
                    await provider.saveOutfit(outfit.id);
                  }
                },
                onError: (message) {
                  failed = true;
                  messenger.showSnackBar(SnackBar(content: Text(message)));
                },
              );
              if (!failed) {
                messenger.showSnackBar(
                  const SnackBar(content: Text('Outfit saved')),
                );
              }
            },
            child: const Text('Save outfit'),
          ),
        ],
      ),
    );
  }
}
