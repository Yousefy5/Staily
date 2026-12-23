/// Web implementation of TfliteBackend: flutter_litert depends on dart:ffi,
/// which does not exist on Web, so this file must NEVER import
/// package:flutter_litert (directly or transitively) - it always reports
/// the classifier as unavailable. Selected via conditional import from
/// clothing_classifier_service.dart - do not import this file directly.
library;

class TfliteBackend {
  TfliteBackend._();

  /// Always returns null on Web - there is no backend to load. Callers
  /// treat this identically to "model failed to load" on other platforms:
  /// analyze() falls back to color-only results.
  static Future<TfliteBackend?> tryLoad(String assetPath) async => null;

  void run(Object input, Object output) {
    throw UnsupportedError(
      'TfliteBackend.run() is not available on Web - tryLoad() always '
      'returns null here, so this should never be reachable.',
    );
  }

  void close() {}
}
