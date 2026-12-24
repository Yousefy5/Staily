import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/logic/providers/closet_provider.dart';
import 'package:staily_app/logic/providers/weather_provider.dart';
import 'package:staily_app/logic/services/error_handler.dart';
import 'package:staily_app/ui/theme/app_colors.dart';
import 'package:staily_app/ui/widgets/weather_card.dart';

class CanIWearItScreen extends StatefulWidget {
  const CanIWearItScreen({super.key});

  @override
  State<CanIWearItScreen> createState() => _CanIWearItScreenState();
}

class _CanIWearItScreenState extends State<CanIWearItScreen> {
  static const _seasons = ['summer', 'autumn', 'winter'];

  // The id, not the object: items are re-read from the database after a write.
  String? _itemId;
  String? _chosenSeason;
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<WeatherProvider>().refresh();
    });
  }

  /// The season the user picked, otherwise the one today's weather suggests.
  String? get _season =>
      _chosenSeason ?? context.read<WeatherProvider>().weather?.season;

  Future<void> _wearToday(ClothingItem item) async {
    final closet = context.read<ClosetProvider>();
    final messenger = ScaffoldMessenger.of(context);
    var message = 'Added one wear to ${item.name}';
    item.wearCount++;
    await runSafely(
      () => closet.updateItem(item),
      onError: (error) {
        item.wearCount--;
        message = error;
      },
    );
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  void _check() {
    if (_itemId == null || _season == null) {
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
    context.watch<WeatherProvider>();
    final item = context.read<ClosetProvider>().itemById(_itemId ?? '');
    return Scaffold(
      appBar: AppBar(title: const Text('Can I Wear It?')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const WeatherCard(),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: item?.id,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Item',
                border: OutlineInputBorder(),
              ),
              items: items
                  .map(
                      (i) => DropdownMenuItem(value: i.id, child: Text(i.name)))
                  .toList(),
              onChanged: (v) => setState(() {
                _itemId = v;
                _checked = false;
              }),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              // A new key shows the new suggestion when the weather arrives.
              key: ValueKey(_season),
              initialValue: _season,
              decoration: const InputDecoration(
                labelText: 'Season',
                border: OutlineInputBorder(),
              ),
              items: _seasons
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() {
                _chosenSeason = v;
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
            if (_checked && item != null) ...[
              const SizedBox(height: 24),
              _buildResult(item, items),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResult(ClothingItem item, List<ClothingItem> all) {
    final ok = item.season == 'all' || item.season == _season;
    final matches = all.where((i) => item.fitsWith.contains(i.id)).toList();
    return Card(
      color: ok ? AppColors.verdictOkBg : AppColors.verdictNoBg,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: AppColors.textLight),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(ok ? Icons.check_circle : Icons.cancel,
                      color:
                          ok ? AppColors.verdictOkFg : AppColors.verdictNoFg),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      ok ? 'Yes, you can wear it' : 'Not a good idea',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(ok
                  ? '${item.name} works for $_season.'
                  : '${item.name} is a ${item.season} piece, not for $_season.'),
              if (ok && matches.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('Goes well with:'),
                const SizedBox(height: 4),
                ...matches.map((m) => Text('• ${m.name}')),
              ],
              if (ok) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textLight),
                  onPressed: () => _wearToday(item),
                  child: const Text("I'm wearing it today"),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
