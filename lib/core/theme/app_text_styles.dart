import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Text styles from the Figma text styles (Inter; "letterSpacing: 1" in
/// Figma is 1%).
abstract final class AppTextStyles {
  static const _inter = 'Inter';

  /// Display 2/Display M — Medium 56/64.
  static TextStyle get display2 => TextStyle(
    fontFamily: _inter,
    fontSize: 56,
    fontWeight: FontWeight.w500,
    height: 64 / 56,
    letterSpacing: -1.12,
    color: AppColors.textBrandHover,
  );

  /// Heading/H4 — Bold 28/36.
  static TextStyle get h4 => TextStyle(
    fontFamily: _inter,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 36 / 28,
    letterSpacing: -0.28,
    color: AppColors.textPrimary,
  );

  /// Heading/H5 — Bold 24/32.
  static TextStyle get h5 => TextStyle(
    fontFamily: _inter,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 32 / 24,
    color: AppColors.textPrimary,
  );

  /// Heading/H6 — Bold 20/28.
  static TextStyle get h6 => TextStyle(
    fontFamily: _inter,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 28 / 20,
    color: AppColors.textPrimary,
  );

  /// Body 1/Body R — Regular 16/24.
  static TextStyle get body1 => TextStyle(
    fontFamily: _inter,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
    color: AppColors.textPrimary,
  );

  /// Body 1/Body M — Medium 16/24.
  static TextStyle get body1Medium => TextStyle(
    fontFamily: _inter,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 24 / 16,
    color: AppColors.textPrimary,
  );

  /// Body 1/Body B — Bold 16/24.
  static TextStyle get body1Bold => TextStyle(
    fontFamily: _inter,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 24 / 16,
    color: AppColors.textPrimary,
  );

  /// Body 2/Body R — Regular 14/20.
  static TextStyle get body2 => TextStyle(
    fontFamily: _inter,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    color: AppColors.textSecondaryHover,
  );

  /// Body 2/Body M — Medium 14/20.
  static TextStyle get body2Medium => TextStyle(
    fontFamily: _inter,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
    color: AppColors.textPrimary,
  );

  /// Body 2/Body B — Bold 14/20.
  static TextStyle get body2Bold => TextStyle(
    fontFamily: _inter,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 20 / 14,
    color: AppColors.textPrimary,
  );

  /// Caption 1/Caption R — Regular 12/16.
  static TextStyle get caption1 => TextStyle(
    fontFamily: _inter,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
    letterSpacing: 0.12,
    color: AppColors.textPrimary,
  );

  /// Caption 1/Caption M — Medium 12/16.
  static TextStyle get caption1Medium => TextStyle(
    fontFamily: _inter,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    letterSpacing: 0.12,
    color: AppColors.textPrimary,
  );

  /// Caption 1/Caption B — Bold 12/16.
  static TextStyle get caption1Bold => TextStyle(
    fontFamily: _inter,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 16 / 12,
    letterSpacing: 0.12,
    color: AppColors.textPrimary,
  );

  /// Caption 2/Caption M — Medium 10/14.
  static TextStyle get caption2Medium => TextStyle(
    fontFamily: _inter,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    height: 14 / 10,
    letterSpacing: 0.1,
    color: AppColors.textPrimary,
  );

  /// Caption 2/Caption B — Bold 10/14.
  static TextStyle get caption2Bold => TextStyle(
    fontFamily: _inter,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    height: 14 / 10,
    letterSpacing: 0.1,
    color: AppColors.textPrimary,
  );

  /// Caption 2/Caption R — Regular 10/14.
  static TextStyle get caption2 => TextStyle(
    fontFamily: _inter,
    fontSize: 10,
    fontWeight: FontWeight.w400,
    height: 14 / 10,
    letterSpacing: 0.1,
    color: AppColors.textTertiary,
  );

  /// Subheading/3 — 16/32. Figma names Poppins, but Poppins has no Cyrillic
  /// glyphs, so the Mongolian labels use Inter.
  static TextStyle get subheading3 => TextStyle(
    fontFamily: _inter,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 32 / 16,
    color: AppColors.textPrimary,
  );
}
