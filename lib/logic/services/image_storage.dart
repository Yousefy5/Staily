import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Returns the path of the chosen photo, or null if the user cancelled.
typedef PhotoPicker = Future<String?> Function({required bool fromCamera});

/// Keeps item photos inside the app's own folder. The database stores a path
/// relative to that folder, because iOS moves the folder between updates.
class ImageStorage {
  static const folder = 'clothing_images';

  final Directory root;
  final PhotoPicker pick;

  ImageStorage(this.root, {this.pick = _pickWithImagePicker});

  static Future<ImageStorage> create() async =>
      ImageStorage(await getApplicationDocumentsDirectory());

  static Future<String?> _pickWithImagePicker({
    required bool fromCamera,
  }) async {
    final file = await ImagePicker().pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    return file?.path;
  }

  /// True for photos this class saved, false for bundled assets.
  static bool isStored(String path) => path.startsWith('$folder/');

  File fileFor(String storedPath) => File(p.join(root.path, storedPath));

  /// Copies [sourcePath] into app storage and returns the path to save.
  Future<String> save(String sourcePath, String itemId) async {
    final extension = p.extension(sourcePath).toLowerCase();
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final stored = '$folder/$itemId-$stamp$extension';
    final target = fileFor(stored);
    await target.parent.create(recursive: true);
    await File(sourcePath).copy(target.path);
    return stored;
  }

  /// Does nothing for assets or files that are already gone. A file that
  /// cannot be removed is only wasted space, so it is not reported.
  Future<void> delete(String path) async {
    if (!isStored(path)) return;
    try {
      final file = fileFor(path);
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // Ignored: see above.
    }
  }
}
