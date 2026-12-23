/// Non-web implementation of ClothingImage's non-asset-path rendering: reads
/// the real file saved by LocalImageStore. Selected via conditional import
/// from clothing_image.dart - do not import this file directly.
library;

import 'dart:io';

import 'package:flutter/material.dart';

Widget buildLocalImage(
  BuildContext context,
  String path, {
  BoxFit? fit,
  Widget Function(BuildContext, Object, StackTrace?)? errorBuilder,
}) {
  return Image.file(File(path), fit: fit, errorBuilder: errorBuilder);
}
