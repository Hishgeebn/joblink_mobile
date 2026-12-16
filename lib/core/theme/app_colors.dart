import 'package:material_ui/material_ui.dart';

/// The accent colours offered on the theme screen ("Системийн өнгө өөрчлөгч").
/// Purple is the design's own brand palette.
enum AppAccent {
  purple(Color(0xFF8061ED)),
  blue(Color(0xFF4389E8)),
  teal(Color(0xFF20A995)),
  orange(Color(0xFFE99542)),
  red(Color(0xFFDB5B5B)),
  indigo(Color(0xFF5969D9));

  const AppAccent(this.swatch);

  /// The colour of its circle on the theme screen.
  final Color swatch;
}

/// One set of colour tokens.
class AppPalette {
  const AppPalette({
    required this.bgPrimary,
    required this.bgSecondary,
    required this.bgBrandPrimary,
    required this.bgBrandSecondary,
    required this.bgSuccessPrimary,
    required this.bgWarningPrimary,
    required this.bgBrandBubble,
    required this.bgContainer,
    required this.bgBrandSolidHover,
    required this.bgErrorPrimary,
    required this.bgSuccessSecondary,
    required this.bgPrimaryAlt,
    required this.textPrimary,
    required this.textSecondary,
    required this.textSecondaryHover,
    required this.textTertiary,
    required this.textBrand,
    required this.textBrandStrong,
    required this.textBrandHover,
    required this.fgTextPrimary,
    required this.fgSecondary,
    required this.fgQuaternary,
    required this.fgDisabled,
    required this.fgSecondaryHover,
    required this.borderPrimary,
    required this.actionPrimary,
    required this.actionBorderBrand,
    required this.btnPrimary,
    required this.strokePrimary,
    required this.strokeHover,
    required this.strokeSecondary,
    required this.sheetHandle,
  });

  final Color bgPrimary,
      bgSecondary,
      bgBrandPrimary,
      bgBrandSecondary,
      bgSuccessPrimary,
      bgWarningPrimary;
  final Color bgBrandBubble,
      bgContainer,
      bgBrandSolidHover,
      bgErrorPrimary,
      bgSuccessSecondary,
      bgPrimaryAlt;
  final Color textPrimary,
      textSecondary,
      textSecondaryHover,
      textTertiary,
      textBrand,
      textBrandStrong,
      textBrandHover;
  final Color fgTextPrimary,
      fgSecondary,
      fgQuaternary,
      fgDisabled,
      fgSecondaryHover,
      borderPrimary;
  final Color actionPrimary,
      actionBorderBrand,
      btnPrimary,
      strokePrimary,
      strokeHover,
      strokeSecondary,
      sheetHandle;

  /// The Figma variables.
  static const light = AppPalette(
    bgPrimary: Color(0xFFFFFFFF),
    bgSecondary: Color(0xFFF5F5F5),
    bgBrandPrimary: Color(0xFFF9F9FF),
    bgBrandSecondary: Color(0xFFE5E3FF),
    bgSuccessPrimary: Color(0xFFDCFCE7),
    bgWarningPrimary: Color(0xFFFEF9C3),
    bgBrandBubble: Color(0xFFCCC8FF),
    bgContainer: Color(0xFF372F96),
    bgBrandSolidHover: Color(0xFF4B43BE),
    bgErrorPrimary: Color(0xFFFEE2E2),
    bgSuccessSecondary: Color(0xFFBBF7D0),
    bgPrimaryAlt: Color(0xFFFAFAFA),
    textPrimary: Color(0xFF171717),
    textSecondary: Color(0xFF525252),
    textSecondaryHover: Color(0xFF404040),
    textTertiary: Color(0xFFA3A3A3),
    textBrand: Color(0xFF6C63FF),
    textBrandStrong: Color(0xFF5D54E0),
    textBrandHover: Color(0xFF4B43BE),
    fgTextPrimary: Color(0xFF000000),
    fgSecondary: Color(0xFFD4D4D4),
    fgQuaternary: Color(0xFF737373),
    fgDisabled: Color(0xFFD4D4D4),
    fgSecondaryHover: Color(0xFFE5E5E5),
    borderPrimary: Color(0xFFD4D4D4),
    actionPrimary: Color(0xFF6C63FF),
    actionBorderBrand: Color(0xFFE5E3FF),
    btnPrimary: Color(0xFF5D54E0),
    strokePrimary: Color(0xFF5D54E0),
    strokeHover: Color(0xFF4B43BE),
    strokeSecondary: Color(0xFF9F9AFF),
    sheetHandle: Color(0xFFD9D9D9),
  );

  /// Not in the design: dark greys with the same brand colours, tuned for
  /// contrast.
  static const dark = AppPalette(
    bgPrimary: Color(0xFF1E1E22),
    bgSecondary: Color(0xFF121214),
    bgBrandPrimary: Color(0xFF1C1B2B),
    bgBrandSecondary: Color(0xFF2D2A55),
    bgSuccessPrimary: Color(0xFF123320),
    bgWarningPrimary: Color(0xFF3A3210),
    bgBrandBubble: Color(0xFF3B366E),
    bgContainer: Color(0xFF2A2470),
    bgBrandSolidHover: Color(0xFF6C63FF),
    bgErrorPrimary: Color(0xFF3B1717),
    bgSuccessSecondary: Color(0xFF1B4D2C),
    bgPrimaryAlt: Color(0xFF19191D),
    textPrimary: Color(0xFFF2F2F2),
    textSecondary: Color(0xFFC4C4C4),
    textSecondaryHover: Color(0xFFD4D4D4),
    textTertiary: Color(0xFF8C8C8C),
    textBrand: Color(0xFF9F9AFF),
    textBrandStrong: Color(0xFF8C85FF),
    textBrandHover: Color(0xFFB4AFFF),
    fgTextPrimary: Color(0xFFFFFFFF),
    fgSecondary: Color(0xFF4A4A50),
    fgQuaternary: Color(0xFFA3A3A3),
    fgDisabled: Color(0xFF3A3A40),
    fgSecondaryHover: Color(0xFF2E2E33),
    borderPrimary: Color(0xFF3A3A40),
    actionPrimary: Color(0xFF8C85FF),
    actionBorderBrand: Color(0xFF2D2A55),
    btnPrimary: Color(0xFF5D54E0),
    strokePrimary: Color(0xFF8C85FF),
    strokeHover: Color(0xFF9F9AFF),
    strokeSecondary: Color(0xFF5D54E0),
    sheetHandle: Color(0xFF4A4A50),
  );

  /// [base] with its brand colours swapped for [accent]'s.
  AppPalette withAccent(AppAccent accent, {required bool dark}) {
    if (accent == AppAccent.purple) return this;
    final c = accent.swatch;
    Color mix(Color to, double t) => Color.lerp(c, to, t)!;
    final soft = dark
        ? mix(const Color(0xFF1E1E22), 0.7)
        : mix(Colors.white, 0.82);
    return AppPalette(
      bgPrimary: bgPrimary,
      bgSecondary: bgSecondary,
      bgBrandPrimary: dark
          ? mix(const Color(0xFF121214), 0.88)
          : mix(Colors.white, 0.95),
      bgBrandSecondary: soft,
      bgSuccessPrimary: bgSuccessPrimary,
      bgWarningPrimary: bgWarningPrimary,
      bgBrandBubble: dark
          ? mix(const Color(0xFF1E1E22), 0.5)
          : mix(Colors.white, 0.65),
      bgContainer: mix(Colors.black, 0.4),
      bgBrandSolidHover: dark ? c : mix(Colors.black, 0.15),
      bgErrorPrimary: bgErrorPrimary,
      bgSuccessSecondary: bgSuccessSecondary,
      bgPrimaryAlt: bgPrimaryAlt,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      textSecondaryHover: textSecondaryHover,
      textTertiary: textTertiary,
      textBrand: dark ? mix(Colors.white, 0.35) : c,
      textBrandStrong: dark ? mix(Colors.white, 0.25) : mix(Colors.black, 0.1),
      textBrandHover: dark ? mix(Colors.white, 0.45) : mix(Colors.black, 0.25),
      fgTextPrimary: fgTextPrimary,
      fgSecondary: fgSecondary,
      fgQuaternary: fgQuaternary,
      fgDisabled: fgDisabled,
      fgSecondaryHover: fgSecondaryHover,
      borderPrimary: borderPrimary,
      actionPrimary: dark ? mix(Colors.white, 0.25) : c,
      actionBorderBrand: soft,
      btnPrimary: mix(Colors.black, 0.1),
      strokePrimary: dark ? mix(Colors.white, 0.25) : mix(Colors.black, 0.1),
      strokeHover: mix(Colors.black, 0.25),
      strokeSecondary: mix(Colors.white, 0.4),
      sheetHandle: sheetHandle,
    );
  }
}

/// Colour tokens of the current theme. [use] switches them; the app then
/// rebuilds from the top so every widget reads the new values.
abstract final class AppColors {
  static AppPalette _p = AppPalette.light;
  static bool _dark = false;
  static AppAccent _accent = AppAccent.purple;

  static bool get isDark => _dark;
  static AppAccent get accent => _accent;

  static void use({required bool dark, required AppAccent accent}) {
    _dark = dark;
    _accent = accent;
    _p = (dark ? AppPalette.dark : AppPalette.light).withAccent(
      accent,
      dark: dark,
    );
  }

  // Background
  static Color get bgPrimary => _p.bgPrimary;
  static Color get bgSecondary => _p.bgSecondary;
  static Color get bgBrandPrimary => _p.bgBrandPrimary;
  static Color get bgBrandSecondary => _p.bgBrandSecondary;
  static Color get bgSuccessPrimary => _p.bgSuccessPrimary;
  static Color get bgWarningPrimary => _p.bgWarningPrimary;
  static Color get bgBrandBubble => _p.bgBrandBubble;
  static Color get bgContainer => _p.bgContainer;
  static Color get bgBrandSolidHover => _p.bgBrandSolidHover;
  static Color get bgErrorPrimary => _p.bgErrorPrimary;
  static Color get bgSuccessSecondary => _p.bgSuccessSecondary;
  static Color get bgPrimaryAlt => _p.bgPrimaryAlt;

  // Text
  static Color get textPrimary => _p.textPrimary;
  static Color get textSecondary => _p.textSecondary;
  static Color get textSecondaryHover => _p.textSecondaryHover;
  static Color get textTertiary => _p.textTertiary;
  static Color get textBrand => _p.textBrand;
  static Color get textBrandStrong => _p.textBrandStrong;
  static Color get textBrandHover => _p.textBrandHover;

  /// Black in light mode, white in dark: for text and icons the design draws
  /// in pure black.
  static Color get onSurface => _dark ? Colors.white : Colors.black;

  // Foreground
  static Color get fgTextPrimary => _p.fgTextPrimary;
  static Color get fgSecondary => _p.fgSecondary;
  static Color get fgQuaternary => _p.fgQuaternary;
  static Color get fgDisabled => _p.fgDisabled;
  static Color get fgSecondaryHover => _p.fgSecondaryHover;
  static const fgWarning = Color(0xFFEAB308);

  // Border
  static Color get borderPrimary => _p.borderPrimary;

  // Action
  static Color get actionPrimary => _p.actionPrimary;
  static Color get actionBorderBrand => _p.actionBorderBrand;
  static Color get btnPrimary => _p.btnPrimary;
  static Color get strokePrimary => _p.strokePrimary;
  static Color get strokeHover => _p.strokeHover;
  static Color get strokeSecondary => _p.strokeSecondary;
  static Color get sheetHandle => _p.sheetHandle;

  // Status colours, the same in both themes.
  static const error = Color(0xFFDC2626);
  static const errorSoft = Color(0xFFF87171);
  static const success = Color(0xFF16A34A);
  static const successStrong = Color(0xFF15803D);
}
