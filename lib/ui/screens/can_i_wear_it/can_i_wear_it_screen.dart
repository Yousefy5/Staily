import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/logic/providers/closet_provider.dart';
import 'package:staily_app/ui/theme/app_colors.dart';

class CanIWearItScreen extends StatefulWidget {
  const CanIWearItScreen({super.key});

  @override
  State<CanIWearItScreen> createState() => _CanIWearItScreenState();
}

class _CanIWearItScreenState extends State<CanIWearItScreen> {
  static const _seasons = ['summer', 'autumn', 'winter'];

  ClothingItem? _item;
  String? _season;
  bool _checked = false;

  bool get _seasonOk =>
      _item!.season == 'all' || _item!.season == _season;

  void _check() {
    if (_item == null || _season == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose an item and a season')),
      );
      return;
    }
    setState(() => _checked = true);
  }

  @override
  Widget build(BuildContext context) {
    final items = context.watch<ClosetProvider>().items;
    return Scaffold(
      appBar: AppBar(title: const Text('Can I Wear It?')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<ClothingItem>(
              value: _item,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Item',
                border: OutlineInputBorder(),
              ),
              items: items
                  .map((i) => DropdownMenuItem(value: i, child: Text(i.name)))
                  .toList(),
              onChanged: (v) => setState(() {
                _item = v;
                _checked = false;
              }),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _season,
              decoration: const InputDecoration(
                labelText: 'Season',
                border: OutlineInputBorder(),
              ),
              items: _seasons
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() {
                _season = v;
                _checked = false;
              }),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _check,
                child: const Text('Check'),
              ),
            ),
            if (_checked && _item != null) ...[
              const SizedBox(height: 24),
              _buildResult(items),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResult(List<ClothingItem> all) {
    final ok = _seasonOk;
    final matches = all.where((i) => _item!.fitsWith.contains(i.id)).toList();
    return Card(
      color: ok ? AppColors.verdictOkBg : AppColors.verdictNoBg,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(ok ? Icons.check_circle : Icons.cancel,
                    color: ok ? AppColors.verdictOkFg : AppColors.verdictNoFg),
                const SizedBox(width: 8),
                Text(
                  ok ? 'Yes, you can wear it' : 'Not a good idea',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(ok
                ? '${_item!.name} works for $_season.'
                : '${_item!.name} is a ${_item!.season} piece, not for $_season.'),
            if (ok && matches.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('Goes well with:'),
              const SizedBox(height: 4),
              ...matches.map((m) => Text('• ${m.name}')),
            ],
          ],
        ),
      ),
    );
  }
}