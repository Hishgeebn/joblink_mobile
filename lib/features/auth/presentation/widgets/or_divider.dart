import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/l10n/tr.dart';

/// "—— Эсвэл ——" between the form and the Google button.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final line = appSvg(AppAssets.dividerLine, width: 92, height: 0.5);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSpacing.md,
      children: [
        line,
        Text(tr('Эсвэл'), style: AppTextStyles.caption1Medium),
        line,
      ],
    );
  }
}
