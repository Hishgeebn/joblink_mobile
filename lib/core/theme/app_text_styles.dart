import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Text styles from the Figma text styles.
abstract final class AppTextStyles {
  static const _inter = 'Inter';

  /// Heading/H6 — Inter Bold 20/28.
  static const h6 = TextStyle(
    fontFamily: _inter,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 28 / 20,
    color: AppColors.textPrimary,
  );

  /// Body 2/Body R — Inter Regular 14/20.
  static const body2 = TextStyle(
    fontFamily: _inter,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    color: AppColors.textSecondaryHover,
  );

  /// Subheading/3 — 16/32. Figma names Poppins, but Poppins has no Cyrillic
  /// glyphs, so the Mongolian labels use Inter.
  static const subheading3 = TextStyle(
    fontFamily: _inter,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 32 / 16,
    color: AppColors.textPrimary,
  );
}
