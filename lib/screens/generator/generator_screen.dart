import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/outfit_provider.dart';
import 'outfit_result_screen.dart';

class GeneratorScreen extends StatefulWidget {
  const GeneratorScreen({super.key});

  @override
  State<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends State<GeneratorScreen> {
  static const _occasions = ['casual', 'outing', 'university', 'gym', 'night out'];
  static const _styles = ['streetwear', 'minimal', 'comfy', 'smart casual', 'sporty'];
  static const _weathers = ['Sunny', 'Hot', 'Cold', 'Cloudy', 'Cool', 'Clear', 'Rainy'];

  String? _occasion;
  String? _style;
  String? _weather;

  void _generate() {
    if (_occasion == null || _style == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose an occasion and a style')),
      );
      return;
    }
    try {
      final outfit = context.read<OutfitProvider>().generateOutfit(
            occasion: _occasion,
            style: _style,
            weather: _weather,
          );
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => OutfitResultScreen(outfit: outfit)),
      );
    } on StateError {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No outfit matches these choices, try others')),
      );
    }
  }

  Widget _dropdown(String label, List<String> options, String? value,
      ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Generator')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _dropdown('Occasion', _occasions, _occasion, (v) => setState(() => _occasion = v)),
            _dropdown('Style', _styles, _style, (v) => setState(() => _style = v)),
            _dropdown('Weather (optional)', _weathers, _weather, (v) => setState(() => _weather = v)),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(onPressed: _generate, child: const Text('Generate outfit')),
            ),
          ],
        ),
      ),
    );
  }
}