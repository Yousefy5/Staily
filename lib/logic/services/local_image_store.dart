/// Persists a picked clothing photo so it survives after the image picker's
/// own temporary file is gone, and the app can keep showing it later in the
/// same session.
///
/// Mobile/desktop: copies the bytes into the app's documents directory under
/// clothing_images/ and returns that file's absolute path - a normal path
/// usable with dart:io's File and Image.file.
///
/// Web: there is no durable per-app filesystem to copy into. The bytes are
/// kept in an in-memory cache (ClothingImage widget reads from it) keyed by a
/// synthetic path, so the photo displays for the rest of this session; it is
/// NOT persisted across a page reload. This is a deliberate, documented
/// limitation - see docs/phase2_testing.md.
library;

import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'web_image_cache.dart' if (dart.library.io) 'local_image_store_io.dart' as platform;

class LocalImageStore {
  /// Saves [bytes] and returns a path to use as ClothingItem.imagePath.
  /// [suggestedExtension] should include the dot, e.g. '.jpg'.
  static Future<String> save(Uint8List bytes, {String suggestedExtension = '.jpg'}) {
    return platform.saveClothingImage(bytes, suggestedExtension);
  }

  /// True if [path] looks like a bundled Flutter asset path rather than a
  /// locally-saved photo.
  static bool isAssetPath(String path) => path.startsWith('assets/');

  /// On web only: bytes previously cached by [save] for this synthetic path,
  /// or null if not found (including: not web, or not in this session).
  static Uint8List? webCachedBytes(String path) => platform.getCachedBytes(path);

  static String fileName(String path) => p.basename(path);
}
