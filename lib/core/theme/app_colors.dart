import 'package:material_ui/material_ui.dart';

/// Color tokens from the Figma variables.
abstract final class AppColors {
  // Background
  static const bgPrimary = Color(0xFFFFFFFF);
  static const bgSecondary = Color(0xFFF5F5F5);
  static const bgBrandPrimary = Color(0xFFF9F9FF);
  static const bgBrandSecondary = Color(0xFFE5E3FF);
  static const bgSuccessPrimary = Color(0xFFDCFCE7);
  static const bgWarningPrimary = Color(0xFFFEF9C3);
  static const bgBrandBubble = Color(0xFFCCC8FF);
  static const bgContainer = Color(0xFF372F96);
  static const bgBrandSolidHover = Color(0xFF4B43BE);
  static const bgErrorPrimary = Color(0xFFFEE2E2);
  static const bgSuccessSecondary = Color(0xFFBBF7D0);
  static const bgPrimaryAlt = Color(0xFFFAFAFA);

  // Text
  static const textPrimary = Color(0xFF171717);
  static const textSecondary = Color(0xFF525252);
  static const textSecondaryHover = Color(0xFF404040);
  static const textTertiary = Color(0xFFA3A3A3);
  static const textBrand = Color(0xFF6C63FF);
  static const textBrandStrong = Color(0xFF5D54E0);
  static const textBrandHover = Color(0xFF4B43BE);

  // Foreground
  static const fgTextPrimary = Color(0xFF000000);
  static const fgSecondary = Color(0xFFD4D4D4);
  static const fgQuaternary = Color(0xFF737373);
  static const fgDisabled = Color(0xFFD4D4D4);
  static const fgSecondaryHover = Color(0xFFE5E5E5);
  static const fgWarning = Color(0xFFEAB308);

  // Border
  static const borderPrimary = Color(0xFFD4D4D4);

  // Action
  static const actionPrimary = Color(0xFF6C63FF);
  static const actionBorderBrand = Color(0xFFE5E3FF);
  static const btnPrimary = Color(0xFF5D54E0);
  static const strokePrimary = Color(0xFF5D54E0);
  static const strokeHover = Color(0xFF4B43BE);
  static const strokeSecondary = Color(0xFF9F9AFF);
  static const sheetHandle = Color(0xFFD9D9D9);

  // Not in the design tokens: form errors and met requirements.
  static const error = Color(0xFFDC2626);
  static const success = Color(0xFF16A34A);
  static const successStrong = Color(0xFF15803D);
}
