import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/logic/providers/closet_provider.dart';
import 'package:staily_app/ui/routes/app_routes.dart';
import 'package:staily_app/ui/theme/app_colors.dart';
import 'package:staily_app/ui/widgets/item_image.dart';

class StyleItemScreen extends StatelessWidget {
  final ClothingItem item;

  const StyleItemScreen({super.key, required this.item});

  Widget _image(String path) => ItemImage(
        path,
        fallback: Container(
          color: AppColors.imagePlaceholder,
          child: const Icon(Icons.checkroom, size: 40),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final closet = context.watch<ClosetProvider>();
    final item = closet.itemById(this.item.id);
    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Style this item')),
        body: const Center(child: Text('This item is no longer available.')),
      );
    }
    final others = closet.items.where((o) => o.id != item.id);
    var matches = others
        .where(
            (o) => item.fitsWith.contains(o.id) || o.fitsWith.contains(item.id))
        .toList();
    // Items added by the user have no recorded matches yet, so suggest
    // other kinds of clothing that suit the same season.
    final suggested = matches.isEmpty;
    if (suggested) {
      matches = others
          .where((o) =>
              o.type != item.type &&
              (o.season == item.season ||
                  o.season == 'all' ||
                  item.season == 'all'))
          .toList();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Style this item')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 220,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: _image(item.imagePath),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            item.name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Text(
            suggested ? 'Other pieces for this season' : 'Goes well with',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          if (matches.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text('No matching items yet')),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: matches.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, i) {
                final m = matches[i];
                return GestureDetector(
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.itemDetails,
                    arguments: m,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                              width: double.infinity,
                              child: _image(m.imagePath)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(m.name,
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
