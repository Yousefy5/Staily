// Step 3 validation: compares the Dart color detector's output against the
// Python reference dump (test/fixtures/color_reference.json, produced by
// `AI model/12thproject/src/export_color_reference.py`) on the same real
// clothing photos.
//
// This is a standalone dev-time script, not part of the shipped app - run it
// with:
//   dart run tool/compare_color_detector.dart
//
// It is NOT a `flutter test` because it needs real file I/O against the repo's
// asset files, which is simplest as a plain Dart CLI script.

import 'dart:convert';
import 'dart:io';
import 'dart:math' show sqrt;

import 'package:image/image.dart' as img;
import 'package:staily_app/logic/services/color_detection/color_detector.dart';

Future<void> main() async {
  final referenceFile = File('test/fixtures/color_reference.json');
  if (!referenceFile.existsSync()) {
    stderr.writeln(
      'Missing ${referenceFile.path}. Generate it first with:\n'
      '  (from "AI model/12thproject") .venv\\Scripts\\python.exe src\\export_color_reference.py',
    );
    exitCode = 1;
    return;
  }

  final reference = jsonDecode(await referenceFile.readAsString()) as List;

  print(
    '${'asset'.padRight(65)} ${'python'.padRight(10)} ${'dart'.padRight(10)} '
    '${'match'.padRight(6)} ${'rgb dist'.padRight(9)} fallback(py/dart)',
  );
  print('-' * 120);

  var matches = 0;
  var total = 0;
  var worstRgbDistance = 0.0;

  for (final entry in reference) {
    final assetPath = entry['asset_path'] as String;
    final pythonColor = entry['color_name'] as String;
    final pythonRgb = (entry['rgb'] as List).cast<int>();
    final pythonFallback = entry['used_fallback'] as bool;

    final file = File(assetPath);
    if (!file.existsSync()) {
      print('[skip] missing file: $assetPath');
      continue;
    }

    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      print('[skip] could not decode: $assetPath');
      continue;
    }

    final result = detectDominantColor(decoded);
    total++;

    final match = result.colorName == pythonColor;
    if (match) matches++;

    final dr = result.r - pythonRgb[0];
    final dg = result.g - pythonRgb[1];
    final db = result.b - pythonRgb[2];
    final dist = sqrt((dr * dr + dg * dg + db * db).toDouble());
    if (dist > worstRgbDistance) worstRgbDistance = dist;

    final shortName = assetPath.length > 65
        ? '...${assetPath.substring(assetPath.length - 62)}'
        : assetPath;

    print(
      '${shortName.padRight(65)} ${pythonColor.padRight(10)} '
      '${result.colorName.padRight(10)} ${(match ? 'yes' : 'NO').padRight(6)} '
      '${dist.toStringAsFixed(1).padRight(9)} $pythonFallback/${result.usedFallback}',
    );
  }

  print('');
  print('Color-name agreement: $matches/$total');
  print('Worst-case RGB distance (Dart vs Python dominant color): '
      '${worstRgbDistance.toStringAsFixed(1)}');
  print('');
  print('Known, documented differences (see color_detector.dart docs):');
  print('  - k-means centroid seeding uses Dart\'s Random(0), not numpy\'s PCG64');
  print('  - 128x128 resize uses the image package\'s bilinear filter, not Pillow\'s');
  print('These can shift the dominant RGB by a few values without changing the');
  print('resulting color name; a mismatch above is worth a closer look.');
}
