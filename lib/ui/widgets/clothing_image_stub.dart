/// Web implementation of ClothingImage's non-asset-path rendering: there is
/// no on-disk file to open, so this reads from LocalImageStore's in-memory
/// web cache instead. Selected via conditional import from
/// clothing_image.dart - do not import this file directly.
library;

import 'package:flutter/material.dart';

import 'package:staily_app/logic/services/local_image_store.dart';

Widget buildLocalImage(
  BuildContext context,
  String path, {
  BoxFit? fit,
  Widget Function(BuildContext, Object, StackTrace?)? errorBuilder,
}) {
  final bytes = LocalImageStore.webCachedBytes(path);
  if (bytes == null) {
    return errorBuilder?.call(context, 'Image not available on web', null) ??
        const SizedBox.shrink();
  }
  return Image.memory(bytes, fit: fit, errorBuilder: errorBuilder);
}
