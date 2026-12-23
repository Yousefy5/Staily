/// Non-web implementation of LocalImageStore: real files in the app's
/// documents directory. Selected via conditional import from
/// local_image_store.dart - do not import this file directly.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<String> saveClothingImage(Uint8List bytes, String suggestedExtension) async {
  final docsDir = await getApplicationDocumentsDirectory();
  final imagesDir = Directory(p.join(docsDir.path, 'clothing_images'));
  if (!await imagesDir.exists()) {
    await imagesDir.create(recursive: true);
  }
  final fileName = 'item_${DateTime.now().millisecondsSinceEpoch}$suggestedExtension';
  final file = File(p.join(imagesDir.path, fileName));
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}

/// Not used on non-web platforms - real files are read directly from disk.
Uint8List? getCachedBytes(String path) => null;
