import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/logic/providers/closet_provider.dart';
import 'package:staily_app/logic/services/error_handler.dart';
import 'package:staily_app/ui/routes/app_routes.dart';
import 'package:staily_app/ui/theme/app_colors.dart';
import 'package:staily_app/ui/widgets/item_actions.dart';
import 'package:staily_app/ui/widgets/item_image.dart';

class ClosetScreen extends StatefulWidget {
  const ClosetScreen({super.key});

  @override
  State<ClosetScreen> createState() => _ClosetScreenState();
}

class _ClosetScreenState extends State<ClosetScreen> {
  static const _types = ['all', 'top', 'bottom', 'shoes', 'accessory', 'outer', 'dress'];
  static const _seasons = ['all', 'summer', 'autumn', 'winter', 'spring'];
  final _search = TextEditingController();
  String _filter = 'all';
  String _season = 'all';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final closet = context.watch<ClosetProvider>();
    final items = closet.search(
      query: _search.text,
      type: _filter == 'all' ? null : _filter,
      season: _season == 'all' ? null : _season,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Closet')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.addItem),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('closet-search'),
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(_search.clear),
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: _season,
                  items: _seasons
                      .map((s) => DropdownMenuItem(
                            value: s,
                            child: Text(s == 'all' ? 'all seasons' : s),
                          ))
                      .toList(),
                  onChanged: (s) => setState(() => _season = s ?? 'all'),
                ),
              ],
            ),
          ),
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
                ? Center(
                    child: Text(closet.items.isEmpty
                        ? 'No items here yet'
                        : 'No items match your search'),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220,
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
                      child: ItemImage(
                        item.imagePath,
                        fallback: Container(
                          color: cs.surface,
                          child: Icon(Icons.checkroom,
                              size: 40, color: cs.primary),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    child: IconButton(
                      tooltip: 'Delete ${item.name}',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => confirmAndDeleteItem(context, item),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: IconButton(
                      icon: Icon(
                        item.isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: item.isFavorite ? AppColors.favorite : null,
                      ),
                      onPressed: () {
                        final messenger = ScaffoldMessenger.of(context);
                        runSafely(
                          () => context
                              .read<ClosetProvider>()
                              .toggleFavorite(item.id),
                          onError: (m) => showMessage(messenger, m),
                        );
                      },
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
