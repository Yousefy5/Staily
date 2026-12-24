/// Local, on-device clothing analysis: Fashion-MNIST type classification
/// (via the TFLite model converted in Phase 2 Step 1-2) plus dominant-color
/// detection (the Dart port in color_detection/color_detector.dart).
///
/// No network calls, no Flask server - this mirrors the exact preprocessing
/// used by the Python prototype's app.py/clothing_classifier.py so the model
/// (unmodified, read-only asset) behaves the same as it was validated to.
///
/// Platform note: flutter_litert has no official Flutter Web support, so on
/// web [isClassifierAvailable] stays false and only color detection runs
/// (pure Dart, works everywhere); callers should fall back to manual type
/// entry in that case. This is a deliberate, documented scope boundary, not
/// a bug - see Phase 2 Step 6 notes in docs/.
///
/// flutter_litert depends on dart:ffi, which does not compile for Web, so
/// this file never imports it directly - it goes through TfliteBackend, a
/// conditional-import wrapper (tflite_backend_io.dart on Android/other
/// platforms, tflite_backend_stub.dart on Web) with an identical API.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'color_detection/color_detector.dart';
import 'tflite_backend_stub.dart' if (dart.library.io) 'tflite_backend_io.dart';

/// Matches clothing_classifier.py's CLASS_NAMES exactly - do not reorder,
/// the index is the model's output position.
const List<String> kFashionMnistClassNames = [
  'T-shirt/top',
  'Trouser',
  'Pullover',
  'Dress',
  'Coat',
  'Sandal',
  'Shirt',
  'Sneaker',
  'Bag',
  'Ankle boot',
];

class TypePrediction {
  final String name;
  final double confidencePercent;
  const TypePrediction(this.name, this.confidencePercent);
}

/// Combined result of one analyze() call. Deliberately a structured model,
/// not a single formatted string, so the UI can show/edit each part.
class ClothingPrediction {
  /// Raw Fashion-MNIST class name (e.g. "Shirt"), or null if the classifier
  /// was unavailable (web, or local model init failure).
  final String? type;
  final double typeConfidence;
  final List<TypePrediction> allTypePredictions;

  final String color;
  final String colorHex;
  final bool colorUsedFallback;

  /// Human-readable combined label, e.g. "Navy Shirt" or just "Navy" if type
  /// classification wasn't available.
  final String description;

  final bool classifierAvailable;

  const ClothingPrediction({
    required this.type,
    required this.typeConfidence,
    required this.allTypePredictions,
    required this.color,
    required this.colorHex,
    required this.colorUsedFallback,
    required this.description,
    required this.classifierAvailable,
  });
}

class ClothingAnalysisException implements Exception {
  final String message;
  const ClothingAnalysisException(this.message);
  @override
  String toString() => message;
}

class ClothingClassifierService {
  static const _modelAsset = 'assets/models/clothing_classifier.tflite';

  TfliteBackend? _interpreter;
  bool _initAttempted = false;

  /// True once a (successful or failed) init attempt has happened.
  bool get isInitialized => _initAttempted;

  /// True if the on-device classifier loaded and can run. False on web
  /// (unsupported) or if the asset failed to load - either way, analyze()
  /// still works and returns a color-only result.
  bool get isClassifierAvailable => _interpreter != null;

  Future<void> _ensureInitialized() async {
    if (_initAttempted) return;
    _initAttempted = true;
    _interpreter = await TfliteBackend.tryLoad(_modelAsset);
  }

  /// Runs color detection (always, pure Dart) and type classification (when
  /// available) on the given image bytes. Throws [ClothingAnalysisException]
  /// only for a genuinely unreadable image - a missing/unavailable
  /// classifier is NOT an error, it just omits the type fields.
  Future<ClothingPrediction> analyze(Uint8List imageBytes) async {
    await _ensureInitialized();

    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) {
      throw const ClothingAnalysisException(
        "That file doesn't look like a supported image (JPG/PNG/WEBP).",
      );
    }
    final oriented = img.bakeOrientation(decoded);

    final colorResult = detectDominantColor(oriented);

    List<TypePrediction> typePredictions = const [];
    if (_interpreter != null) {
      try {
        typePredictions = _classify(oriented);
      } catch (_) {
        typePredictions = const []; // fall back to color-only, don't crash
      }
    }

    final topType = typePredictions.isNotEmpty ? typePredictions.first : null;
    final description = topType != null
        ? '${colorResult.colorName} ${topType.name}'
        : colorResult.colorName;

    return ClothingPrediction(
      type: topType?.name,
      typeConfidence: topType?.confidencePercent ?? 0,
      allTypePredictions: typePredictions,
      color: colorResult.colorName,
      colorHex: colorResult.hex,
      colorUsedFallback: colorResult.usedFallback,
      description: description,
      classifierAvailable: _interpreter != null,
    );
  }

  List<TypePrediction> _classify(img.Image image) {
    final interpreter = _interpreter!;
    final input = _preprocess(image);
    final output = [List.filled(kFashionMnistClassNames.length, 0.0)];
    interpreter.run(input, output);
    final scores = output[0];

    final indices = List<int>.generate(scores.length, (i) => i)
      ..sort((a, b) => scores[b].compareTo(scores[a]));
    return [
      for (final i in indices)
        TypePrediction(kFashionMnistClassNames[i], scores[i] * 100),
    ];
  }

  /// Mirrors clothing_classifier.py's preprocess_for_classifier() exactly:
  /// grayscale -> invert if the border is bright -> pad-to-28x28 preserving
  /// aspect ratio (letterboxed on black), then normalize to [0, 1].
  ///
  /// One substitution: Pillow's ImageOps.pad uses LANCZOS; the `image`
  /// package has no Lanczos filter, so this uses its highest-quality option
  /// (cubic) instead. Documented in docs/tflite_conversion.md.
  List<List<List<List<double>>>> _preprocess(img.Image rgbImage) {
    final gray = img.grayscale(rgbImage);

    final border = <int>[];
    for (int x = 0; x < gray.width; x++) {
      border.add(gray.getPixel(x, 0).r.toInt());
      border.add(gray.getPixel(x, gray.height - 1).r.toInt());
    }
    for (int y = 0; y < gray.height; y++) {
      border.add(gray.getPixel(0, y).r.toInt());
      border.add(gray.getPixel(gray.width - 1, y).r.toInt());
    }
    border.sort();
    final mid = border.length ~/ 2;
    final medianBorder = border.length.isOdd
        ? border[mid].toDouble()
        : (border[mid - 1] + border[mid]) / 2.0;

    final normalized = medianBorder > 127 ? img.invert(gray) : gray;

    const target = 28;
    final scale = math.min(target / normalized.width, target / normalized.height);
    final newW = math.max(1, (normalized.width * scale).round());
    final newH = math.max(1, (normalized.height * scale).round());
    final resized = img.copyResize(
      normalized,
      width: newW,
      height: newH,
      interpolation: img.Interpolation.cubic,
    );

    final canvas = img.Image(width: target, height: target);
    img.fill(canvas, color: img.ColorRgb8(0, 0, 0));
    final offsetX = ((target - newW) / 2).round();
    final offsetY = ((target - newH) / 2).round();
    img.compositeImage(canvas, resized, dstX: offsetX, dstY: offsetY);

    return [
      List.generate(
        target,
        (y) => List.generate(
          target,
          (x) => [canvas.getPixel(x, y).r / 255.0],
        ),
      ),
    ];
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}
