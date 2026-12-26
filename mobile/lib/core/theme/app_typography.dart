import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTypography {
  static const fontFamily = 'Cairo';

  static TextTheme textTheme(Locale locale) {
    final height = locale.languageCode == 'ar' ? 1.6 : 1.4;

    TextStyle style(double size, FontWeight weight, [Color? color]) => TextStyle(
          fontFamily: fontFamily,
          fontSize: size,
          fontWeight: weight,
          height: height,
          letterSpacing: 0, // Letter spacing breaks Arabic joining.
          color: color ?? AppColors.textPrimary,
        );

    const regular = FontWeight.w400, semi = FontWeight.w600, bold = FontWeight.w700;

    return TextTheme(
      headlineMedium: style(28, bold), // Display
      titleLarge: style(22, bold),
      titleMedium: style(18, semi),
      titleSmall: style(14, semi),
      bodyLarge: style(16, regular),
      bodyMedium: style(14, regular),
      bodySmall: style(12, regular, AppColors.textSecondary), // Caption
      labelLarge: style(14, semi),
      labelMedium: style(12, semi),
      labelSmall: style(12, regular),
    );
  }
}
