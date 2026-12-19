import 'package:flutter/material.dart';

import 'package:staily_app/ui/theme/app_colors.dart';
import 'package:staily_app/ui/theme/app_text_styles.dart';

class StailyColors extends ThemeExtension<StailyColors> {
  final Color success;

  const StailyColors({required this.success});

  @override
  StailyColors copyWith({Color? success}) =>
      StailyColors(success: success ?? this.success);

  @override
  StailyColors lerp(StailyColors? other, double t) => this;
}

/// Warm/sepia surfaces used by the About and Profile screens.
class StailyWarmPalette extends ThemeExtension<StailyWarmPalette> {
  final Color bg;
  final Color card;
  final Color track;
  final Color text;
  final Color subText;
  final Color border;
  final Color accent;
  final Color onAccent;

  const StailyWarmPalette({
    required this.bg,
    required this.card,
    required this.track,
    required this.text,
    required this.subText,
    required this.border,
    required this.accent,
    required this.onAccent,
  });

  @override
  StailyWarmPalette copyWith({
    Color? bg,
    Color? card,
    Color? track,
    Color? text,
    Color? subText,
    Color? border,
    Color? accent,
    Color? onAccent,
  }) =>
      StailyWarmPalette(
        bg: bg ?? this.bg,
        card: card ?? this.card,
        track: track ?? this.track,
        text: text ?? this.text,
        subText: subText ?? this.subText,
        border: border ?? this.border,
        accent: accent ?? this.accent,
        onAccent: onAccent ?? this.onAccent,
      );

  @override
  StailyWarmPalette lerp(StailyWarmPalette? other, double t) => this;

  static const light = StailyWarmPalette(
    bg: AppColors.warmBgLight,
    card: AppColors.warmCardLight,
    track: AppColors.warmTrackLight,
    text: AppColors.warmTextLight,
    subText: AppColors.warmSubTextLight,
    border: AppColors.warmBorderLight,
    accent: AppColors.warmAccent,
    onAccent: AppColors.onWarmAccent,
  );

  static const dark = StailyWarmPalette(
    bg: AppColors.warmBgDark,
    card: AppColors.warmCardDark,
    track: AppColors.warmTrackDark,
    text: AppColors.warmTextDark,
    subText: AppColors.warmSubTextDark,
    border: AppColors.warmBorderDark,
    accent: AppColors.warmAccent,
    onAccent: AppColors.onWarmAccent,
  );

  static StailyWarmPalette of(BuildContext context) =>
      Theme.of(context).extension<StailyWarmPalette>() ?? light;
}

abstract class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: AppColors.bgLight,
        colorScheme: const ColorScheme.light(
          primary: AppColors.accentLight,
          onPrimary: AppColors.onAccentLight,
          surface: AppColors.cardLight,
          surfaceContainer: AppColors.cardLight,
          onSurface: AppColors.textLight,
          onSurfaceVariant: AppColors.textSecLight,
          outlineVariant: AppColors.borderLight,
          surfaceContainerHighest: AppColors.surfaceLight,
        ),
        
        textTheme: const TextTheme(
          displaySmall: AppTextStyles.displaySmall,
          headlineLarge: AppTextStyles.headlineLarge,
          headlineMedium: AppTextStyles.headlineMedium,
          headlineSmall: AppTextStyles.headlineSmall,
          titleLarge: AppTextStyles.titleLarge,
          titleMedium: AppTextStyles.titleMedium,
          titleSmall: AppTextStyles.titleSmall,
          bodyLarge: AppTextStyles.bodyLarge,
          bodyMedium: AppTextStyles.bodyMedium,
          bodySmall: AppTextStyles.bodySmall,
          labelLarge: AppTextStyles.labelLarge,
          labelMedium: AppTextStyles.labelMedium,
          labelSmall: AppTextStyles.labelSmall,
        ),
        extensions: const [
          StailyColors(success: AppColors.successLight),
          StailyWarmPalette.light,
        ],
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        fontFamily: 'Poppins ',
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bgDark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.accentDark,
          onPrimary: AppColors.onAccentDark,
          surface: AppColors.cardDark,
          surfaceContainer: AppColors.cardDark,
          onSurface: AppColors.textDark,
          onSurfaceVariant: AppColors.textSecDark,
          outlineVariant: AppColors.borderDark,
          surfaceContainerHighest: AppColors.surfaceDark,
        ),
        textTheme: const TextTheme(
          displaySmall: AppTextStyles.displaySmall,
          headlineLarge: AppTextStyles.headlineLarge,
          headlineMedium: AppTextStyles.headlineMedium,
          headlineSmall: AppTextStyles.headlineSmall,
          titleLarge: AppTextStyles.titleLarge,
          titleMedium: AppTextStyles.titleMedium,
          titleSmall: AppTextStyles.titleSmall,
          bodyLarge: AppTextStyles.bodyLarge,
          bodyMedium: AppTextStyles.bodyMedium,
          bodySmall: AppTextStyles.bodySmall,
          labelLarge: AppTextStyles.labelLarge,
          labelMedium: AppTextStyles.labelMedium,
          labelSmall: AppTextStyles.labelSmall,
        ),
        extensions: const [
          StailyColors(success: AppColors.successDark),
          StailyWarmPalette.dark,
        ],
      );
}
