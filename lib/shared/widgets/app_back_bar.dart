import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// White top bar with a back arrow and a title. Paints behind the status bar.
class AppBackBar extends StatelessWidget {
  const AppBackBar({
    super.key,
    required this.title,
    this.onBack,
    this.showBack = true,
  });

  final String title;

  /// Defaults to popping the current route.
  final VoidCallback? onBack;

  /// Off on tab roots, which have nowhere to go back to.
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.bgPrimary,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 60,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                if (showBack)
                  SizedBox.square(
                    dimension: 44,
                    child: IconButton(
                      onPressed: onBack ?? () => context.pop(),
                      padding: EdgeInsets.zero,
                      tooltip: 'Буцах',
                      icon: SvgPicture.asset(
                        AppAssets.arrowLeft,
                        width: 24,
                        height: 24,
                      ),
                    ),
                  ),
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.body1Bold,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
