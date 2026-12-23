import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/logic/providers/closet_provider.dart';
import 'package:staily_app/ui/theme/app_colors.dart';
import 'package:staily_app/ui/widgets/category_chart.dart';
import 'package:staily_app/ui/widgets/state_view.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  Map<String, int> _countBy(List<ClothingItem> items, String Function(ClothingItem) key) {
    final counts = <String, int>{};
    for (final i in items) {
      counts[key(i)] = (counts[key(i)] ?? 0) + 1;
    }
    return counts;
  }

  Widget _statCard(String label, String value) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }

  Widget _barSection(String title, Map<String, int> counts, int total) {
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  SizedBox(width: 90, child: Text(e.key)),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: total == 0 ? 0 : e.value / total,
                      minHeight: 10,
                      backgroundColor: AppColors.progressTrack,
                      color: AppColors.progressFill,
                      ),
                  ),
                  const SizedBox(width: 8),
                  Text('${e.value}'),
                ],
              ),
            )),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = context.watch<ClosetProvider>().items;
    final favorites = items.where((i) => i.isFavorite).length;
    final mostWorn = items.where((i) => i.wearCount > 0).toList()
      ..sort((a, b) => b.wearCount.compareTo(a.wearCount));

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: StateView(
        status: items.isEmpty ? ViewStatus.empty : ViewStatus.content,
        emptyTitle: 'Your closet is empty',
        emptyMessage: 'Add some items to see your wardrobe numbers.',
        child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    _statCard('Items', '${items.length}'),
                    _statCard('Favorites', '$favorites'),
                  ]),
                  const SizedBox(height: 16),
                  const Text('Items per category',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  CategoryChart(counts: _countBy(items, (i) => i.type)),
                  const SizedBox(height: 16),
                  _barSection('By season', _countBy(items, (i) => i.season), items.length),
                  _barSection('By color', _countBy(items, (i) => i.color.trim().toLowerCase()), items.length),
                  const Text('Most worn',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (mostWorn.isEmpty)
                    const Text('No wears recorded yet')
                  else
                    ...mostWorn.take(3).map((i) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(i.name),
                          trailing: Text('${i.wearCount}x'),
                        )),
                ],
              ),
            ),
      ),
    );
  }
}