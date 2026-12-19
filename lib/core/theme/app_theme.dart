import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/motion/motion.dart';
import 'app_colors.dart';

abstract final class AppTheme {
  /// For the current [AppColors] palette.
  static ThemeData get current => ThemeData(
    useMaterial3: true,
    brightness: AppColors.isDark ? Brightness.dark : Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.btnPrimary,
      brightness: AppColors.isDark ? Brightness.dark : Brightness.light,
      primary: AppColors.btnPrimary,
      surface: AppColors.bgPrimary,
    ),
    scaffoldBackgroundColor: AppColors.bgSecondary,
    fontFamily: 'Inter',
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: AppPageTransitionsBuilder(),
        TargetPlatform.iOS: AppPageTransitionsBuilder(),
        TargetPlatform.linux: AppPageTransitionsBuilder(),
        TargetPlatform.macOS: AppPageTransitionsBuilder(),
        TargetPlatform.windows: AppPageTransitionsBuilder(),
        TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
      },
    ),
  );

  /// Status-bar icons that read on the top bar.
  static SystemUiOverlayStyle get systemOverlay => SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: AppColors.isDark
        ? Brightness.light
        : Brightness.dark,
    statusBarBrightness: AppColors.isDark ? Brightness.dark : Brightness.light,
  );
}
