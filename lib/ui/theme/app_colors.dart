import 'package:flutter/material.dart';

abstract class AppColors {
  // Light Mode
  static const Color bgLight = Color(0xFFF7F5F2);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFE8E0D5);
  static const Color textLight = Color(0xFF2B2B2B);
  static const Color textSecLight = Color(0xFF6B6760);
  static const Color borderLight = Color(0xFFD9D2C7);
  static const Color accentLight = Color(0xFFC8734A);
  static const Color onAccentLight = Color(0xFF161616);
  static const Color successLight = Color(0xFF7A8B6F);

  // Dark Mode
  static const Color bgDark = Color(0xFF161616);
  static const Color cardDark = Color(0xFF1E1E1E);
  static const Color surfaceDark = Color(0xFF262626);
  static const Color textDark = Color(0xFFF2EFEA);
  static const Color textSecDark = Color(0xFFA09B93);
  static const Color borderDark = Color(0xFF363636);
  static const Color accentDark = Color(0xFFE08C63);
  static const Color onAccentDark = Color(0xFF161616);
  static const Color successDark = Color(0xFF98AB8C);

  // Warm palette (About / Profile) - Light Mode
  static const Color warmBgLight = Color(0xFFEDE8DC);
  static const Color warmCardLight = Color(0xFFF6F3EC);
  static const Color warmTrackLight = Color(0xFFDCD3BF);
  static const Color warmTextLight = Color(0xFF1B1A17);
  static const Color warmSubTextLight = Color(0xFF6B665C);
  static const Color warmBorderLight = Color(0xFFDDD6C6);

  // Warm palette (About / Profile) - Dark Mode
  static const Color warmBgDark = Color(0xFF1E1B18);
  static const Color warmCardDark = Color(0xFF2A2622);
  static const Color warmTrackDark = Color(0xFF3A342E);
  static const Color warmTextDark = Color(0xFFF2EEE6);
  static const Color warmSubTextDark = Color(0xFFA39D90);
  static const Color warmBorderDark = Color(0xFF3A342E);

  // Warm palette accent (same in both modes)
  static const Color warmAccent = Color(0xFFB5643C);
  static const Color onWarmAccent = Color(0xFFFFFFFF);

  // Misc tokens used in a handful of screens, pulled out of Flutter's
  // Colors.* so no screen references Colors.* / Color(0x..) directly.
  static const Color favorite = Color(0xFFF44336); // Colors.red
  static const Color imagePlaceholder = Color(0xFFEEEEEE); // Colors.grey.shade200
  static const Color mutedIcon = Color(0xFF9E9E9E); // Colors.grey
  static const Color progressTrack = Color(0xFFE0E0E0); // Colors.grey.shade300
  static const Color progressFill = Color(0xFFC8774E);
  static const Color verdictOkBg = Color(0xFFE8F5E9); // Colors.green.shade50
  static const Color verdictOkFg = Color(0xFF4CAF50); // Colors.green
  static const Color verdictNoBg = Color(0xFFFFEBEE); // Colors.red.shade50
  static const Color verdictNoFg = Color(0xFFF44336); // Colors.red
  static const Color chipSelectedBg = Color(0xDD000000); // Colors.black87
  static const Color onChipSelected = Color(0xFFFFFFFF);
  static const Color onDarkOverlay = Color(0xFFFFFFFF); // Colors.white on hero/dark surfaces
}
