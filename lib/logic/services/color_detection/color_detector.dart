/// Dominant clothing color detection - a Dart port of the Python prototype at
/// `AI model/12thproject/src/color_detection/color_detector.py`.
///
/// Kept as close as practical to the original: same pipeline stages, same
/// tuned constants, same HSV bucket thresholds. See the class/function docs
/// below for the handful of unavoidable differences (resize algorithm and
/// k-means random seed source), which are also covered in
/// `docs/color_detector_dart_vs_python.md`.
///
/// Pipeline (identical to the Python version):
///   1. Downsample to 128x128.
///   2. Estimate background color from the image border; build a foreground
///      mask by RGB distance from it.
///   3. Keep only the largest 4-connected foreground region.
///   4. k-means (k=3) over the foreground pixels; take the largest cluster
///      as the dominant color.
///   5. Convert to HSV and bucket into a named color.
library;

import 'dart:collection';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// Matches Python's COLOR_NAMES exactly.
const List<String> kColorNames = [
  'Black', 'White', 'Gray', 'Red', 'Orange', 'Yellow',
  'Green', 'Blue', 'Navy', 'Purple', 'Pink', 'Brown', 'Beige',
];

const int _maskWorkSize = 128;
const double _backgroundDistanceThreshold = 38.0;
const double _minForegroundFraction = 0.03;
const double _maxForegroundFraction = 0.97;

class ColorDetectionResult {
  final String colorName;
  final int r;
  final int g;
  final int b;
  final String hex;

  /// Row-major boolean foreground mask at [maskSize] x [maskSize] resolution.
  final List<bool> mask;
  final int maskSize;

  /// True if background removal was skipped/failed (e.g. busy background) and
  /// the whole image was clustered instead - same meaning as the Python
  /// `used_fallback` flag.
  final bool usedFallback;

  const ColorDetectionResult({
    required this.colorName,
    required this.r,
    required this.g,
    required this.b,
    required this.hex,
    required this.mask,
    required this.maskSize,
    required this.usedFallback,
  });

  @override
  String toString() =>
      'ColorDetectionResult($colorName, rgb=($r,$g,$b), hex=$hex, usedFallback=$usedFallback)';
}

class _Hsv {
  final double h;
  final double s;
  final double v;
  const _Hsv(this.h, this.s, this.v);
}

/// RGB (0-255 range, may be fractional) -> HSV with h in [0,360), s/v in [0,1].
/// Direct port of color_detector.py's `_rgb_to_hsv`.
_Hsv _rgbToHsv(double r, double g, double b) {
  final rf = r / 255.0;
  final gf = g / 255.0;
  final bf = b / 255.0;
  final maxc = math.max(rf, math.max(gf, bf));
  final minc = math.min(rf, math.min(gf, bf));
  final v = maxc;
  final delta = maxc - minc;
  final s = maxc <= 1e-6 ? 0.0 : delta / maxc;

  double h = 0.0;
  if (delta > 1e-6) {
    final rc = (maxc - rf) / delta;
    final gc = (maxc - gf) / delta;
    final bc = (maxc - bf) / delta;
    double hRaw;
    if (maxc == rf) {
      hRaw = bc - gc;
    } else if (maxc == gf) {
      hRaw = 2.0 + (rc - bc);
    } else {
      hRaw = 4.0 + (gc - rc);
    }
    h = hRaw / 6.0;
    h -= h.floorToDouble(); // Dart % can return negative; match Python's positive-only modulo.
  }
  return _Hsv(h * 360.0, s, v);
}

/// Median color of the image border - direct port of `_estimate_background_color`.
List<double> _estimateBackgroundColor(
  List<int> rgb,
  int width,
  int height, {
  double borderFraction = 0.06,
}) {
  final borderY = math.max(1, (height * borderFraction).toInt());
  final borderX = math.max(1, (width * borderFraction).toInt());
  final rs = <int>[];
  final gs = <int>[];
  final bs = <int>[];

  void addPixel(int x, int y) {
    final idx = (y * width + x) * 3;
    rs.add(rgb[idx]);
    gs.add(rgb[idx + 1]);
    bs.add(rgb[idx + 2]);
  }

  for (int y = 0; y < borderY; y++) {
    for (int x = 0; x < width; x++) {
      addPixel(x, y);
    }
  }
  for (int y = math.max(0, height - borderY); y < height; y++) {
    for (int x = 0; x < width; x++) {
      addPixel(x, y);
    }
  }
  for (int x = 0; x < borderX; x++) {
    for (int y = 0; y < height; y++) {
      addPixel(x, y);
    }
  }
  for (int x = math.max(0, width - borderX); x < width; x++) {
    for (int y = 0; y < height; y++) {
      addPixel(x, y);
    }
  }

  return [_median(rs), _median(gs), _median(bs)];
}

/// numpy-style median: for an even count, averages the two middle values
/// (so it can return a fractional value, unlike a typical integer median).
double _median(List<int> values) {
  final sorted = List<int>.from(values)..sort();
  final n = sorted.length;
  if (n % 2 == 1) return sorted[n ~/ 2].toDouble();
  return (sorted[n ~/ 2 - 1] + sorted[n ~/ 2]) / 2.0;
}

/// Keeps only the largest 4-connected True region. Direct port of
/// `_largest_connected_component`, including the top-left-to-bottom-right
/// scan order, so ties break identically to the Python version.
List<bool> _largestConnectedComponent(List<bool> mask, int width, int height) {
  final visited = List<bool>.filled(mask.length, false);
  List<int>? bestComponent;
  int bestSize = 0;

  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      final start = y * width + x;
      if (!mask[start] || visited[start]) continue;

      final queue = Queue<int>()..add(start);
      visited[start] = true;
      final component = <int>[start];

      while (queue.isNotEmpty) {
        final cur = queue.removeFirst();
        final cy = cur ~/ width;
        final cx = cur % width;
        final neighbors = <int>[];
        if (cy > 0) neighbors.add(cur - width);
        if (cy < height - 1) neighbors.add(cur + width);
        if (cx > 0) neighbors.add(cur - 1);
        if (cx < width - 1) neighbors.add(cur + 1);
        for (final n in neighbors) {
          if (mask[n] && !visited[n]) {
            visited[n] = true;
            queue.add(n);
            component.add(n);
          }
        }
      }

      if (component.length > bestSize) {
        bestSize = component.length;
        bestComponent = component;
      }
    }
  }

  final result = List<bool>.filled(mask.length, false);
  if (bestComponent != null) {
    for (final idx in bestComponent) {
      result[idx] = true;
    }
  }
  return result;
}

class _MaskResult {
  final List<bool> mask;
  final bool usedFallback;
  const _MaskResult(this.mask, this.usedFallback);
}

/// Boolean garment mask at working resolution. Direct port of `_foreground_mask`.
_MaskResult _foregroundMask(List<int> rgb, int width, int height) {
  final bg = _estimateBackgroundColor(rgb, width, height);
  final n = width * height;
  final rawMask = List<bool>.filled(n, false);
  int foregroundCount = 0;

  for (int i = 0; i < n; i++) {
    final idx = i * 3;
    final dr = rgb[idx] - bg[0];
    final dg = rgb[idx + 1] - bg[1];
    final db = rgb[idx + 2] - bg[2];
    final dist = math.sqrt(dr * dr + dg * dg + db * db);
    final isFg = dist > _backgroundDistanceThreshold;
    rawMask[i] = isFg;
    if (isFg) foregroundCount++;
  }

  final fraction = foregroundCount / n;
  if (fraction < _minForegroundFraction || fraction > _maxForegroundFraction) {
    return _MaskResult(List<bool>.filled(n, true), true);
  }

  final largest = _largestConnectedComponent(rawMask, width, height);
  final largestCount = largest.where((v) => v).length;
  if (largestCount < n * _minForegroundFraction) {
    return _MaskResult(List<bool>.filled(n, true), true);
  }

  return _MaskResult(largest, false);
}

class _KMeansResult {
  final List<List<double>> centroids; // k entries of [r, g, b]
  final List<int> labels;
  const _KMeansResult(this.centroids, this.labels);
}

/// Minimal k-means over RGB pixels. Direct port of `_kmeans_rgb`.
///
/// UNAVOIDABLE DIFFERENCE from Python: centroid initialization here uses
/// Dart's `math.Random(seed)` (xorshift-based) instead of numpy's PCG64, so
/// the two implementations do not draw the same "random" initial centroids
/// even with the same seed value. In practice this rarely changes the final
/// answer (k=3 on clearly-separated garment/background colors converges to
/// the same clusters regardless of which pixels seed them), and the
/// comparison tool in tool/compare_color_detector.dart checks this directly
/// against the Python reference output.
_KMeansResult _kMeansRgb(
  List<List<int>> pixels, {
  int k = 3,
  int iterations = 12,
  int seed = 0,
}) {
  final n = pixels.length;
  final kUsed = math.max(1, math.min(k, n));
  final rng = math.Random(seed);

  // Sample kUsed distinct pixel indices without replacement (partial Fisher-Yates).
  final indices = List<int>.generate(n, (i) => i);
  for (int i = 0; i < kUsed; i++) {
    final j = i + rng.nextInt(n - i);
    final tmp = indices[i];
    indices[i] = indices[j];
    indices[j] = tmp;
  }

  final centroids = indices
      .sublist(0, kUsed)
      .map((i) => [
            pixels[i][0].toDouble(),
            pixels[i][1].toDouble(),
            pixels[i][2].toDouble(),
          ])
      .toList();

  var labels = List<int>.filled(n, 0);
  for (int iter = 0; iter < iterations; iter++) {
    for (int i = 0; i < n; i++) {
      double bestDist = double.infinity;
      int bestCluster = 0;
      for (int c = 0; c < kUsed; c++) {
        final dr = pixels[i][0] - centroids[c][0];
        final dg = pixels[i][1] - centroids[c][1];
        final db = pixels[i][2] - centroids[c][2];
        final dist = dr * dr + dg * dg + db * db; // squared distance: same argmin as Euclidean
        if (dist < bestDist) {
          bestDist = dist;
          bestCluster = c;
        }
      }
      labels[i] = bestCluster;
    }

    final sums = List.generate(kUsed, (_) => [0.0, 0.0, 0.0]);
    final counts = List<int>.filled(kUsed, 0);
    for (int i = 0; i < n; i++) {
      final c = labels[i];
      sums[c][0] += pixels[i][0];
      sums[c][1] += pixels[i][1];
      sums[c][2] += pixels[i][2];
      counts[c]++;
    }
    for (int c = 0; c < kUsed; c++) {
      if (counts[c] > 0) {
        centroids[c][0] = sums[c][0] / counts[c];
        centroids[c][1] = sums[c][1] / counts[c];
        centroids[c][2] = sums[c][2] / counts[c];
      }
    }
  }

  return _KMeansResult(centroids, labels);
}

/// Maps a single HSV color to one of [kColorNames]. Direct port of
/// `_classify_hsv_to_name` - same heuristic, same thresholds, same ambiguity
/// caveats (maroon vs. brown vs. red, teal vs. green vs. blue, etc.).
String classifyHsvToName(double h, double s, double v) {
  if (v < 0.17) return 'Black';
  if (s < 0.10) return v > 0.85 ? 'White' : 'Gray';

  String base;
  if (h < 15 || h >= 345) {
    base = 'Red';
  } else if (h < 45) {
    base = 'Orange';
  } else if (h < 65) {
    base = 'Yellow';
  } else if (h < 170) {
    base = 'Green';
  } else if (h < 250) {
    base = 'Blue';
  } else if (h < 290) {
    base = 'Purple';
  } else {
    base = 'Pink';
  }

  if (s < 0.22 && v > 0.55 && (base == 'Red' || base == 'Orange' || base == 'Yellow')) {
    return 'Beige';
  }
  if ((base == 'Red' || base == 'Orange') && v < 0.55) return 'Brown';
  if (base == 'Blue' && v < 0.45) return 'Navy';
  if (base == 'Red' && s < 0.55 && v > 0.55) return 'Pink';
  return base;
}

/// Detects the dominant clothing color of an RGB image.
///
/// UNAVOIDABLE DIFFERENCE from Python: resizing to the 128x128 working
/// resolution uses the `image` package's bilinear interpolation, which is a
/// different implementation from Pillow's `Image.Resampling.BILINEAR` (same
/// algorithm family, not bit-identical). This can shift a handful of border
/// pixels by a few RGB values, which only matters for colors that sit
/// exactly on an HSV bucket boundary.
ColorDetectionResult detectDominantColor(img.Image image) {
  final resized = img.copyResize(
    image,
    width: _maskWorkSize,
    height: _maskWorkSize,
    interpolation: img.Interpolation.linear,
  );

  final width = resized.width;
  final height = resized.height;
  final rgb = List<int>.filled(width * height * 3, 0);
  int p = 0;
  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      final pixel = resized.getPixel(x, y);
      rgb[p++] = pixel.r.toInt();
      rgb[p++] = pixel.g.toInt();
      rgb[p++] = pixel.b.toInt();
    }
  }

  final maskResult = _foregroundMask(rgb, width, height);
  var usedFallback = maskResult.usedFallback;

  List<List<int>> pixelsForKMeans = [
    for (int i = 0; i < width * height; i++)
      if (maskResult.mask[i]) [rgb[i * 3], rgb[i * 3 + 1], rgb[i * 3 + 2]],
  ];

  if (pixelsForKMeans.length < 30) {
    pixelsForKMeans = [
      for (int i = 0; i < width * height; i++)
        [rgb[i * 3], rgb[i * 3 + 1], rgb[i * 3 + 2]],
    ];
    usedFallback = true;
  }

  final kmeans = _kMeansRgb(pixelsForKMeans, k: 3);
  final clusterSizes = List<int>.filled(kmeans.centroids.length, 0);
  for (final label in kmeans.labels) {
    clusterSizes[label]++;
  }
  int dominantCluster = 0;
  int maxSize = -1;
  for (int c = 0; c < clusterSizes.length; c++) {
    if (clusterSizes[c] > maxSize) {
      maxSize = clusterSizes[c];
      dominantCluster = c;
    }
  }
  final dominant = kmeans.centroids[dominantCluster];

  // Classify from the unrounded float centroid, same as Python (which only
  // rounds when building the displayed RGB/hex, not before classification).
  final hsv = _rgbToHsv(dominant[0], dominant[1], dominant[2]);
  final colorName = classifyHsvToName(hsv.h, hsv.s, hsv.v);

  final r = dominant[0].round().clamp(0, 255);
  final g = dominant[1].round().clamp(0, 255);
  final b = dominant[2].round().clamp(0, 255);
  final hex = '#'
      '${r.toRadixString(16).padLeft(2, '0')}'
      '${g.toRadixString(16).padLeft(2, '0')}'
      '${b.toRadixString(16).padLeft(2, '0')}';

  return ColorDetectionResult(
    colorName: colorName,
    r: r,
    g: g,
    b: b,
    hex: hex,
    mask: maskResult.mask,
    maskSize: _maskWorkSize,
    usedFallback: usedFallback,
  );
}
