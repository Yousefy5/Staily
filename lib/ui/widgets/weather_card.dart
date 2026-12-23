import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/logic/providers/weather_provider.dart';
import 'package:staily_app/ui/theme/app_spacing.dart';
import 'package:staily_app/ui/widgets/staily_card.dart';

/// Today's weather, with loading, failure, retry and "saved result" states.
class WeatherCard extends StatelessWidget {
  const WeatherCard({super.key});

  Future<void> _changeCity(BuildContext context) async {
    final provider = context.read<WeatherProvider>();
    var text = provider.city;
    final city = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Change city'),
        content: TextFormField(
          initialValue: text,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'City'),
          onChanged: (value) => text = value,
          onFieldSubmitted: (value) => Navigator.pop(dialog, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (city != null) await provider.changeCity(city);
  }

  /// "14:05" for today, "21/12 14:05" for an older result.
  String _when(DateTime time) {
    String two(int n) => n.toString().padLeft(2, '0');
    final clock = '${two(time.hour)}:${two(time.minute)}';
    return DateUtils.isSameDay(time, DateTime.now())
        ? clock
        : '${two(time.day)}/${two(time.month)} $clock';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final weather = provider.weather;
    final error = provider.error;
    final theme = Theme.of(context);

    return StailyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.wb_sunny_outlined),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: weather == null
                    ? Text(provider.isLoading
                        ? "Getting today's weather"
                        : 'No weather yet')
                    : Text(
                        '${weather.temperature.round()}°C, '
                        '${weather.condition} in ${weather.city}',
                        style: theme.textTheme.titleMedium,
                      ),
              ),
              IconButton(
                tooltip: 'Change city',
                icon: const Icon(Icons.edit_location_alt_outlined),
                onPressed: () => _changeCity(context),
              ),
            ],
          ),
          if (provider.isLoading) const LinearProgressIndicator(),
          if (weather != null) ...[
            const SizedBox(height: AppSpacing.s4),
            Text(
              '${error == null ? 'Updated' : 'Saved result from'} '
              '${_when(weather.fetchedAt)}',
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (error != null) ...[
            const SizedBox(height: AppSpacing.s8),
            Text(error, style: TextStyle(color: theme.colorScheme.error)),
            TextButton(
              onPressed: provider.refresh,
              child: const Text('Try again'),
            ),
          ],
        ],
      ),
    );
  }
}
