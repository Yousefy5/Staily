import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/logic/providers/closet_provider.dart';
import 'package:staily_app/logic/services/clothing_classifier_service.dart';
import 'package:staily_app/logic/services/local_image_store.dart';

/// Maps a raw Fashion-MNIST class name (clothing_classifier_service.dart's
/// kFashionMnistClassNames) to this app's own category dropdown. The two
/// taxonomies don't line up 1:1 (10 Fashion-MNIST classes vs. this app's 6
/// categories), so this is a deliberate, approximate mapping - the user can
/// always correct it, since the Type field stays editable.
const Map<String, String> _fashionMnistToAppType = {
  'T-shirt/top': 'top',
  'Shirt': 'top',
  'Pullover': 'top',
  'Coat': 'outer',
  'Dress': 'dress',
  'Trouser': 'bottom',
  'Sandal': 'shoes',
  'Sneaker': 'shoes',
  'Ankle boot': 'shoes',
  'Bag': 'accessory',
};

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  static const _types = ['top', 'bottom', 'shoes', 'accessory', 'outer', 'dress'];
  static const _seasons = ['all', 'summer', 'autumn', 'winter'];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _colorController = TextEditingController();
  final _brandController = TextEditingController();
  final _materialController = TextEditingController();
  String? _type;
  String? _season;

  final _picker = ImagePicker();
  final _classifier = ClothingClassifierService();

  Uint8List? _pickedImageBytes;
  String _pickedImageExtension = '.jpg';
  bool _isAnalyzing = false;
  String? _analysisError;
  ClothingPrediction? _lastPrediction;

  @override
  void dispose() {
    _nameController.dispose();
    _colorController.dispose();
    _brandController.dispose();
    _materialController.dispose();
    _classifier.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_isAnalyzing) return; // one analysis at a time

    XFile? picked;
    try {
      picked = await _picker.pickImage(source: source, imageQuality: 90);
    } catch (_) {
      setState(() {
        _analysisError = source == ImageSource.camera
            ? "Couldn't open the camera."
            : "Couldn't open the gallery.";
      });
      return;
    }
    if (picked == null) return; // user cancelled the picker

    final bytes = await picked.readAsBytes();
    setState(() {
      _pickedImageBytes = bytes;
      _pickedImageExtension = _extensionFor(picked!.name);
      _analysisError = null;
      _lastPrediction = null;
      _isAnalyzing = true;
    });

    try {
      final prediction = await _classifier.analyze(bytes);
      if (!mounted) return;
      setState(() {
        _lastPrediction = prediction;
        _isAnalyzing = false;
        if (prediction.type != null) {
          _type = _fashionMnistToAppType[prediction.type!] ?? _type;
        }
        _colorController.text = prediction.color.toLowerCase();
      });
    } on ClothingAnalysisException catch (e) {
      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
        _analysisError = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
        _analysisError =
            "Couldn't analyze this photo. You can still fill in the details manually.";
      });
    }
  }

  String _extensionFor(String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot == -1) return '.jpg';
    final ext = fileName.substring(dot).toLowerCase();
    return ext.length <= 5 ? ext : '.jpg';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    var imagePath = 'assets/images/placeholder.png';
    final bytes = _pickedImageBytes;
    if (bytes != null) {
      imagePath = await LocalImageStore.save(
        bytes,
        suggestedExtension: _pickedImageExtension,
      );
    }
    if (!mounted) return;

    final item = ClothingItem(
      id: 'item-${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      type: _type!,
      color: _colorController.text.trim().toLowerCase(),
      season: _season!,
      imagePath: imagePath,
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

  Widget _photoPicker(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bytes = _pickedImageBytes;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 1.4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                color: colors.surfaceContainerHighest,
                child: bytes == null
                    ? Center(
                        child: Icon(
                          Icons.add_a_photo_outlined,
                          size: 40,
                          color: colors.onSurfaceVariant,
                        ),
                      )
                    : Image.memory(bytes, fit: BoxFit.cover),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isAnalyzing ? null : () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Gallery'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isAnalyzing ? null : () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Camera'),
                ),
              ),
            ],
          ),
          if (_isAnalyzing) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 8),
                Text('Analyzing photo...', style: theme.textTheme.bodySmall),
              ],
            ),
          ],
          if (!_isAnalyzing && _analysisError != null) ...[
            const SizedBox(height: 8),
            Text(
              _analysisError!,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
            ),
          ],
          if (!_isAnalyzing && _analysisError == null && _lastPrediction != null) ...[
            const SizedBox(height: 8),
            Text(
              _lastPrediction!.type != null
                  ? 'Detected: ${_lastPrediction!.description} '
                      '(${_lastPrediction!.typeConfidence.round()}% confidence). '
                      'Type and color filled in below - feel free to edit them.'
                  : 'Detected color: ${_lastPrediction!.color}. '
                      'Automatic type detection isn\'t available on this platform, '
                      'so pick a type manually below.',
              style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ],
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
              _photoPicker(context),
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
