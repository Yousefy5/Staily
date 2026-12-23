/// Drop-in replacement for `Image.asset(item.imagePath, fit: ..., errorBuilder: ...)`
/// used throughout the app. Existing data (asset paths like
/// 'assets/images/clothes/...') keeps working exactly as before; a path
/// saved by LocalImageStore (a real file on Android/desktop, or a
/// web-session-only cache key on web) is rendered through the right
/// platform-specific image provider instead.
///
/// Every call site that used to call Image.asset(item.imagePath, ...) can
/// switch to ClothingImage(item.imagePath, ...) with the same fit/errorBuilder
/// arguments and no other change.
library;

import 'package:flutter/material.dart';

import 'package:staily_app/logic/services/local_image_store.dart';

import 'clothing_image_stub.dart' if (dart.library.io) 'clothing_image_io.dart' as platform;

class ClothingImage extends StatelessWidget {
  final String path;
  final BoxFit? fit;
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;

  const ClothingImage(this.path, {super.key, this.fit, this.errorBuilder});

  @override
  Widget build(BuildContext context) {
    if (LocalImageStore.isAssetPath(path)) {
      return Image.asset(path, fit: fit, errorBuilder: errorBuilder);
    }
    return platform.buildLocalImage(context, path, fit: fit, errorBuilder: errorBuilder);
  }
}
