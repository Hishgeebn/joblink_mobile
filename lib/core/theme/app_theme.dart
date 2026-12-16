import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.actionPrimary,
      primary: AppColors.actionPrimary,
      surface: AppColors.bgPrimary,
    ),
    scaffoldBackgroundColor: AppColors.bgSecondary,
    fontFamily: 'Inter',
  );

  /// Dark status-bar icons on the white top bar.
  static const systemOverlay = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  );
}
