import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// "—— Эсвэл ——" between the form and the Google button.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final line = SvgPicture.asset(
      AppAssets.dividerLine,
      width: 92,
      height: 0.5,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSpacing.md,
      children: [
        line,
        const Text('Эсвэл', style: AppTextStyles.caption1Medium),
        line,
      ],
    );
  }
}
