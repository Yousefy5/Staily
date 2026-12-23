import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/logic/providers/closet_provider.dart';
import 'package:staily_app/logic/services/error_handler.dart';
import 'package:staily_app/logic/services/image_storage.dart';
import 'package:staily_app/ui/widgets/item_actions.dart';
import 'package:staily_app/ui/widgets/item_image.dart';

/// Adds a new item, or edits [item] when one is given.
class AddItemScreen extends StatefulWidget {
  final ClothingItem? item;

  const AddItemScreen({super.key, this.item});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  static const _types = ['top', 'bottom', 'shoes', 'accessory', 'outer'];
  static const _seasons = ['all', 'summer', 'autumn', 'winter', 'spring'];
  static const _maxLength = 50;

  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.item?.name);
  late final _colorController = TextEditingController(text: widget.item?.color);
  late final _brandController = TextEditingController(text: widget.item?.brand);
  late final _materialController =
      TextEditingController(text: widget.item?.material);
  late String? _type = widget.item?.type;
  late String? _season = widget.item?.season;

  /// A newly picked photo that is not copied into app storage yet.
  String? _pickedPath;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _colorController.dispose();
    _brandController.dispose();
    _materialController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(bool fromCamera) async {
    final storage = context.read<ImageStorage?>();
    if (storage == null) return;
    final messenger = ScaffoldMessenger.of(context);
    String? path;
    try {
      path = await storage.pick(fromCamera: fromCamera);
    } catch (error) {
      debugPrint('$error');
      showMessage(messenger,
          'Could not open the photo. Check the app permissions and try again.');
    }
    if (path != null && mounted) setState(() => _pickedPath = path);
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final closet = context.read<ClosetProvider>();
    final storage = context.read<ImageStorage?>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final old = widget.item;
    setState(() => _saving = true);

    String? newImage;
    final saved = await runSafely<ClothingItem>(
      () async {
        final id = old?.id ?? 'item-${DateTime.now().microsecondsSinceEpoch}';
        if (_pickedPath != null && storage != null) {
          newImage = await storage.save(_pickedPath!, id);
        }
        final item = ClothingItem(
          id: id,
          userId: old?.userId ?? '',
          name: _nameController.text.trim(),
          type: _type!,
          color: _colorController.text.trim().toLowerCase(),
          season: _season!,
          imagePath: newImage ?? old?.imagePath ?? '',
          brand: _brandController.text.trim(),
          material: _materialController.text.trim(),
          fitsWith: old?.fitsWith ?? const [],
          isFavorite: old?.isFavorite ?? false,
          wearCount: old?.wearCount ?? 0,
        );
        await (old == null ? closet.addItem(item) : closet.updateItem(item));
        return item;
      },
      onError: (message) => showMessage(messenger, message),
    );

    if (saved == null) {
      // Do not leave a copied photo that no row points to.
      if (newImage != null) await storage?.delete(newImage!);
      if (mounted) setState(() => _saving = false);
      return;
    }
    if (newImage != null && old != null) await storage?.delete(old.imagePath);
    showMessage(
      messenger,
      old == null
          ? '${saved.name} added to your closet'
          : '${saved.name} updated',
    );
    if (mounted) navigator.pop();
  }

  String? _validate(String? value, {required bool required}) {
    final text = value?.trim() ?? '';
    if (required && text.isEmpty) return 'Required';
    if (text.length > _maxLength) return 'At most $_maxLength characters';
    return null;
  }

  Widget _field(String label, TextEditingController c,
      {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        key: ValueKey('field-$label'),
        controller: c,
        decoration: InputDecoration(
          labelText: required ? label : '$label (optional)',
          border: const OutlineInputBorder(),
        ),
        validator: (v) => _validate(v, required: required),
      ),
    );
  }

  Widget _dropdown(String label, List<String> options, String? value,
      ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        key: ValueKey('field-$label'),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        // A stored value outside the list must still be selectable.
        items: {...options, if (value != null) value}
            .map((o) => DropdownMenuItem(value: o, child: Text(o)))
            .toList(),
        onChanged: onChanged,
        validator: (v) => v == null ? 'Required' : null,
      ),
    );
  }

  Widget _photo() {
    final picked = _pickedPath;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          SizedBox.square(
            dimension: 160,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: picked == null
                  ? ItemImage(widget.item?.imagePath ?? '')
                  : Image.file(
                      File(picked),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Text('This image cannot be read'),
                      ),
                    ),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              TextButton.icon(
                onPressed: () => _pickPhoto(false),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Gallery'),
              ),
              TextButton.icon(
                onPressed: () => _pickPhoto(true),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Camera'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'Add Item' : 'Edit Item'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _photo(),
              _field('Name', _nameController, required: true),
              _dropdown(
                  'Type', _types, _type, (v) => setState(() => _type = v)),
              _field('Color', _colorController, required: true),
              _dropdown('Season', _seasons, _season,
                  (v) => setState(() => _season = v)),
              _field('Brand', _brandController),
              _field('Material', _materialController),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Saving...' : 'Save item'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
