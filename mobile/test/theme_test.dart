import 'package:fixit/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05, y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  test('text color pairs meet WCAG AA', () {
    const pairs = [
      (AppColors.surface, AppColors.primary),
      (AppColors.onAccent, AppColors.accent),
      (AppColors.textPrimary, AppColors.background),
      (AppColors.textSecondary, AppColors.background),
      (AppColors.error, AppColors.surface),
    ];
    for (final (fg, bg) in pairs) {
      expect(contrast(fg, bg), greaterThanOrEqualTo(4.5));
    }
  });
}
