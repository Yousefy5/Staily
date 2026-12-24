import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/data/services/weather_service.dart';
import 'package:staily_app/logic/providers/outfit_provider.dart';
import 'package:staily_app/logic/providers/profile_provider.dart';
import 'package:staily_app/ui/screens/generator/outfit_result_screen.dart';
import 'package:staily_app/ui/theme/app_colors.dart';

class GeneratorScreen extends StatefulWidget {
  const GeneratorScreen({super.key});

  @override
  State<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends State<GeneratorScreen> {
  static const _occasions = ['casual', 'outing', 'university', 'gym', 'night out'];
  static const _styles = ['streetwear', 'minimal', 'comfy', 'smart casual', 'sporty'];

  final _weatherService = OpenMeteoWeatherService();
  CurrentWeather? _weather;
  bool _weatherLoading = true;
  bool _weatherFailed = false;

  String? _occasion = 'casual';
  String? _style = 'streetwear';
  bool _useWeather = false;
  bool _accessories = true;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    final location =
        context.read<ProfileProvider?>()?.profile.location ?? 'Aswan';
    try {
      final weather =
          await _weatherService.fetchCurrentWeather(location: location);
      if (!mounted) return;
      setState(() {
        _weather = weather;
        _weatherLoading = false;
        _weatherFailed = false;
        _useWeather = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _weather = null;
        _weatherLoading = false;
        _weatherFailed = true;
        _useWeather = false;
      });
    }
  }

  IconData _weatherIcon() {
    final code = _weather?.weatherCode;
    if (code == null) return Icons.wb_sunny_outlined;
    if (code == 0) return Icons.wb_sunny_outlined;
    if (code >= 1 && code <= 3) return Icons.cloud_outlined;
    if (code >= 45 && code <= 48) return Icons.foggy;
    if (code >= 51 && code <= 67) return Icons.grain;
    if (code >= 71 && code <= 77) return Icons.ac_unit;
    if (code >= 80 && code <= 82) return Icons.grain;
    if (code >= 95 && code <= 99) return Icons.thunderstorm_outlined;
    return Icons.wb_sunny_outlined;
  }

  void _generate() {
    if (_occasion == null || _style == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose an occasion and a style')),
      );
      return;
    }
    try {
      final outfit = context.read<OutfitProvider>().composeOutfit(
            occasion: _occasion!,
            style: _style!,
            weather: (_useWeather && _weather != null)
                ? _weather!.condition
                : null,
            includeAccessory: _accessories,
          );
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => OutfitResultScreen(outfit: outfit)),
      );
    } on StateError catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  String _cap(String s) => s[0].toUpperCase() + s.substring(1);

  Widget _chips(List<String> options, String? selected, ValueChanged<String> onPick) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((o) {
        final isOn = o == selected;
        return ChoiceChip(
          label: Text(_cap(o)),
          selected: isOn,
          showCheckmark: false,
          selectedColor: AppColors.chipSelectedBg,
          labelStyle: TextStyle(color: isOn ? AppColors.onChipSelected : null),
          onSelected: (_) => onPick(o),
        );
      }).toList(),
    );
  }

  Widget _title(String t) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600)),
      );
      @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Generate')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Pick what you need. We handle the matching.'),
                    const SizedBox(height: 16),
                    Card(
                      child: SwitchListTile(
                        secondary: Icon(_weatherIcon()),
                        title: Text(
                          _weatherLoading
                              ? 'Loading weather...'
                              : _weatherFailed || _weather == null
                                  ? 'Weather unavailable'
                                  : '${_weather!.temperatureC.round()}°C · ${_weather!.condition}',
                        ),
                        subtitle: const Text(
                          "Prefers pieces that match today's weather",
                        ),
                        value: _useWeather,
                        activeThumbColor: cs.primary,
                        onChanged: _weather == null
                            ? null
                            : (v) => setState(() => _useWeather = v),
                      ),
                    ),
                    _title('Occasion'),
                    _chips(_occasions, _occasion, (v) => setState(() => _occasion = v)),
                    _title('Style'),
                    _chips(_styles, _style, (v) => setState(() => _style = v)),
                    const SizedBox(height: 20),
                    Card(
                      child: SwitchListTile(
                        title: const Text('Add accessories'),
                        value: _accessories,
                        activeThumbColor: cs.primary,
                        onChanged: (v) => setState(() => _accessories = v),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _generate,
                  child: const Text('Generate outfit'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}