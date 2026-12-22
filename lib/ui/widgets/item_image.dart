import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/logic/services/image_storage.dart';

/// Shows an item's photo, whether it is a bundled asset or a saved file.
/// Shows [fallback] if it is missing or is not a valid image.
class ItemImage extends StatelessWidget {
  final String path;
  final Widget? fallback;

  const ItemImage(this.path, {super.key, this.fallback});

  @override
  Widget build(BuildContext context) {
    final placeholder = fallback ??
        ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: const Center(child: Icon(Icons.checkroom, size: 40)),
        );
    Widget onError(BuildContext _, Object __, StackTrace? ___) => placeholder;

    if (path.isEmpty) return placeholder;
    if (!ImageStorage.isStored(path)) {
      return Image.asset(path, fit: BoxFit.cover, errorBuilder: onError);
    }
    final storage = context.read<ImageStorage?>();
    if (storage == null) return placeholder;
    final file = storage.fileFor(path);
    if (!file.existsSync()) return placeholder;
    return Image.file(file, fit: BoxFit.cover, errorBuilder: onError);
  }
}
