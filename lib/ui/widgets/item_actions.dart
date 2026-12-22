import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/logic/providers/closet_provider.dart';
import 'package:staily_app/logic/services/error_handler.dart';
import 'package:staily_app/logic/services/image_storage.dart';

void showMessage(ScaffoldMessengerState messenger, String message) {
  messenger.showSnackBar(SnackBar(content: Text(message)));
}

/// Asks first, then deletes the item and its photo. True if it was deleted.
Future<bool> confirmAndDeleteItem(
  BuildContext context,
  ClothingItem item,
) async {
  final closet = context.read<ClosetProvider>();
  final storage = context.read<ImageStorage?>();
  final messenger = ScaffoldMessenger.of(context);

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: const Text('Delete item?'),
      content: Text('"${item.name}" will be removed from your closet.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;

  final deleted = await runSafely<bool>(
    () async {
      await closet.deleteItem(item.id);
      return true;
    },
    onError: (message) => showMessage(messenger, message),
  );
  if (deleted != true) return false;
  await storage?.delete(item.imagePath);
  showMessage(messenger, '${item.name} deleted');
  return true;
}
