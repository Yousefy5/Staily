// Unit tests for the HSV->name bucketing logic ported from
// color_detector.py. These are plain logic assertions (no image I/O), fast
// enough to run on every `flutter test`, complementing the end-to-end
// comparison in tool/compare_color_detector.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:staily_app/logic/services/color_detection/color_detector.dart';

void main() {
  group('classifyHsvToName', () {
    test('very dark value is Black regardless of hue', () {
      expect(classifyHsvToName(210, 0.8, 0.05), 'Black');
    });

    test('low saturation + high value is White', () {
      expect(classifyHsvToName(0, 0.05, 0.95), 'White');
    });

    test('low saturation + mid value is Gray', () {
      expect(classifyHsvToName(0, 0.05, 0.5), 'Gray');
    });

    test('pale warm hue is Beige, not Gray', () {
      // Regression test for the Phase 1 bug: a low-saturation warm hue must
      // not be swallowed by Black/White/Gray before the hue check runs.
      expect(classifyHsvToName(30, 0.15, 0.7), 'Beige');
    });

    test('pale cool hue (pale blue) keeps its base hue, not Beige', () {
      // Regression test: this used to incorrectly return "Beige" for ANY
      // low-saturation color, not just warm ones. A pale blue (e.g. the
      // Phase 1 satin dress sample) must stay "Blue".
      expect(classifyHsvToName(210, 0.17, 0.78), 'Blue');
    });

    test('blue at low value is Navy', () {
      expect(classifyHsvToName(220, 0.5, 0.4), 'Navy');
    });

    test('blue at the Navy/Blue boundary stays Blue at v=0.45 exactly', () {
      expect(classifyHsvToName(220, 0.5, 0.45), 'Blue');
    });

    test('warm hue at low value is Brown', () {
      expect(classifyHsvToName(30, 0.6, 0.4), 'Brown');
    });

    test('red at moderate saturation and high value is Pink', () {
      expect(classifyHsvToName(0, 0.4, 0.8), 'Pink');
    });

    test('saturated red stays Red', () {
      expect(classifyHsvToName(5, 0.9, 0.8), 'Red');
    });

    test('green hue maps to Green', () {
      expect(classifyHsvToName(120, 0.6, 0.6), 'Green');
    });
  });
}
