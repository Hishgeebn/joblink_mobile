import 'package:material_ui/material_ui.dart';

/// Color tokens from the Figma variables.
abstract final class AppColors {
  // Background
  static const bgPrimary = Color(0xFFFFFFFF);
  static const bgSecondary = Color(0xFFF5F5F5);
  static const bgBrandSecondary = Color(0xFFE5E3FF);

  // Text
  static const textPrimary = Color(0xFF171717);
  static const textSecondaryHover = Color(0xFF404040);

  // Foreground
  static const fgTextPrimary = Color(0xFF000000);
  static const fgSecondary = Color(0xFFD4D4D4);
  static const fgQuaternary = Color(0xFF737373);

  // Border
  static const borderPrimary = Color(0xFFD4D4D4);

  // Action
  static const actionPrimary = Color(0xFF6C63FF);
  static const actionBorderBrand = Color(0xFFE5E3FF);
}
