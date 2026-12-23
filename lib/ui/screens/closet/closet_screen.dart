import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/logic/providers/closet_provider.dart';
import 'package:staily_app/ui/routes/app_routes.dart';
import 'package:staily_app/ui/theme/app_colors.dart';
import 'package:staily_app/ui/widgets/clothing_image.dart';

class ClosetScreen extends StatefulWidget {
  const ClosetScreen({super.key});

  @override
  State<ClosetScreen> createState() => _ClosetScreenState();
}

class _ClosetScreenState extends State<ClosetScreen> {
  static const _types = ['all', 'top', 'bottom', 'shoes', 'accessory', 'outer', 'dress'];
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final closet = context.watch<ClosetProvider>();
    final items = _filter == 'all'
        ? closet.items
        : closet.items.where((i) => i.type == _filter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Closet')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.addItem),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: _types
                  .map((t) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(t),
                          selected: _filter == t,
                          onSelected: (_) => setState(() => _filter = t),
                        ),
                      ))
                  .toList(),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('No items here yet'))
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, i) => _ItemTile(item: items[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item});
  final ClothingItem item;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: () => Navigator.of(context)
          .pushNamed(AppRoutes.itemDetails, arguments: item),
      child: Container(
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: ClothingImage(
                        item.imagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: cs.surface,
                          child: Icon(Icons.checkroom, size: 40, color: cs.primary),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: IconButton(
                      icon: Icon(
                        item.isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: item.isFavorite ? AppColors.favorite : null,
                      ),
                      onPressed: () =>
                          context.read<ClosetProvider>().toggleFavorite(item.id),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('${item.type} · ${item.color}',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}