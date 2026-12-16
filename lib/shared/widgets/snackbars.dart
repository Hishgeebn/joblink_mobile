import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_text_styles.dart';

extension SnackBars on BuildContext {
  void showMessage(String message) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: AppTextStyles.body2.copyWith(color: Colors.white),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}
