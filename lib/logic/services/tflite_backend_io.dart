/// Non-web implementation of TfliteBackend: wraps flutter_litert's own
/// Interpreter (Classic API, fromAsset/run/close) with no change to its
/// inference logic. Selected via conditional import from
/// clothing_classifier_service.dart - do not import this file directly.
library;

import 'package:flutter_litert/flutter_litert.dart';

class TfliteBackend {
  final Interpreter _interpreter;

  TfliteBackend._(this._interpreter);

  /// Loads the model at [assetPath]. Returns null (not a thrown error) if
  /// the asset is missing/corrupt or the platform can't run it - callers
  /// treat that identically to "classifier unavailable" on Web.
  static Future<TfliteBackend?> tryLoad(String assetPath) async {
    try {
      final interpreter = await Interpreter.fromAsset(assetPath);
      return TfliteBackend._(interpreter);
    } catch (_) {
      return null;
    }
  }

  void run(Object input, Object output) {
    _interpreter.run(input, output);
  }

  void close() {
    _interpreter.close();
  }
}
