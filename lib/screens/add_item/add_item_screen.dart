import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/clothing_item.dart';
import '../../providers/closet_provider.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  static const _types = ['top', 'bottom', 'shoes', 'accessory', 'hijab', 'dress', 'outer', 'traditional', 'outfit'];
  static const _seasons = ['all', 'summer', 'autumn', 'winter'];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _colorController = TextEditingController();
  final _brandController = TextEditingController();
  final _materialController = TextEditingController();
  String? _type;
  String? _season;

  @override
  void dispose() {
    _nameController.dispose();
    _colorController.dispose();
    _brandController.dispose();
    _materialController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final item = ClothingItem(
      id: 'item-${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      type: _type!,
      color: _colorController.text.trim().toLowerCase(),
      season: _season!,
      imagePath: 'assets/images/placeholder.png',
      brand: _brandController.text.trim(),
      material: _materialController.text.trim(),
    );
    context.read<ClosetProvider>().addItem(item);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${item.name} added to your closet')),
    );
    Navigator.of(context).pop();
  }

  Widget _field(String label, TextEditingController c, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: c,
        decoration: InputDecoration(
          labelText: required ? label : '$label (optional)',
          border: const OutlineInputBorder(),
        ),
        validator: required
            ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
            : null,
      ),
    );
  }

  Widget _dropdown(String label, List<String> options, String? value,
      ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: options
            .map((o) => DropdownMenuItem(value: o, child: Text(o)))
            .toList(),
        onChanged: onChanged,
        validator: (v) => v == null ? 'Required' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Item')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _field('Name', _nameController, required: true),
              _dropdown('Type', _types, _type, (v) => setState(() => _type = v)),
              _field('Color', _colorController, required: true),
              _dropdown('Season', _seasons, _season, (v) => setState(() => _season = v)),
              _field('Brand', _brandController),
              _field('Material', _materialController),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: const Text('Save item'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}