/// Web implementation of LocalImageStore: no durable per-app filesystem is
/// available, so picked photos are kept in an in-memory cache for the
/// current session only. Selected via conditional import from
/// local_image_store.dart - do not import this file directly.
///
/// This is a known, documented limitation (not a bug): a picked photo is
/// shown for the rest of the browser session, but does not survive a page
/// reload, unlike the real on-disk persistence used on Android/other
/// platforms. See docs/phase2_testing.md.
library;

import 'dart:typed_data';

const String _pathPrefix = 'web-image://';

final Map<String, Uint8List> _cache = {};

Future<String> saveClothingImage(Uint8List bytes, String suggestedExtension) async {
  final key = '$_pathPrefix${DateTime.now().millisecondsSinceEpoch}$suggestedExtension';
  _cache[key] = bytes;
  return key;
}

Uint8List? getCachedBytes(String path) => _cache[path];
