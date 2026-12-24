import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/logic/providers/outfit_provider.dart';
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

  String? _occasion = 'casual';
  String? _style = 'streetwear';
  bool _useWeather = true;
  bool _accessories = true;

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
            weather: _useWeather ? 'Sunny' : null,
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
                        secondary: const Icon(Icons.wb_sunny_outlined),
                        title: const Text('24°C · Sunny'),
                        subtitle: const Text('Summer pieces only'),
                        value: _useWeather,
                        activeThumbColor: cs.primary,
                        onChanged: (v) => setState(() => _useWeather = v),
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