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
        ],
      );
}
