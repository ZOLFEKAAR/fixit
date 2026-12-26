import 'package:flutter/material.dart';

/// Tokens from docs/06-ui-ux-design.md, section 2.
abstract final class AppColors {
  static const primary = Color(0xFF1E4E8C);
  static const primaryPressed = Color(0xFF173E70);
  static const primaryTint = Color(0xFFE3EDF9);

  /// Never use as a text color on light backgrounds (contrast 2.1:1).
  static const accent = Color(0xFFF2A33A);
  static const onAccent = Color(0xFF1A2230);

  static const background = Color(0xFFF6F8FB);
  static const surface = Color(0xFFFFFFFF);
  static const divider = Color(0xFFD9DEE7);
  static const fieldBorder = Color(0xFF7C8696);
  static const textPrimary = Color(0xFF1A2230);
  static const textSecondary = Color(0xFF525C6B);

  static const success = Color(0xFF1B7A43);
  static const error = Color(0xFFB3261E);
  static const errorTint = Color(0xFFFCE8E6);
  static const warningText = Color(0xFF7A4F00);
  static const warningTint = Color(0xFFFFF1D6);
}
