import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// White top bar: menu, app name, notifications and profile buttons
/// ("top bar" / "nav bar" in Figma). Paints behind the status bar too.
class AppTopBar extends StatelessWidget {
  const AppTopBar({
    super.key,
    this.title = 'Monday',
    this.onMenu,
    this.onNotifications,
    this.onProfile,
  });

  final String title;
  final VoidCallback? onMenu;
  final VoidCallback? onNotifications;
  final VoidCallback? onProfile;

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
                SizedBox.square(
                  dimension: 44,
                  child: IconButton(
                    onPressed: onMenu,
                    padding: EdgeInsets.zero,
                    icon: SvgPicture.asset(
                      AppAssets.menu,
                      width: 24,
                      height: 24,
                    ),
                  ),
                ),
                Expanded(child: Text(title, style: AppTextStyles.h6)),
                Row(
                  spacing: AppSpacing.sm,
                  children: [
                    _SquareIconButton(
                      asset: AppAssets.bell,
                      onTap: onNotifications,
                      side: const BorderSide(color: AppColors.borderPrimary),
                    ),
                    _SquareIconButton(
                      asset: AppAssets.profile,
                      onTap: onProfile,
                      color: AppColors.bgBrandSecondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SquareIconButton extends StatelessWidget {
  const _SquareIconButton({
    required this.asset,
    this.onTap,
    this.color,
    this.side = BorderSide.none,
  });

  final String asset;
  final VoidCallback? onTap;
  final Color? color;
  final BorderSide side;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color ?? Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: side,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(
          dimension: 40,
          child: Center(child: SvgPicture.asset(asset, width: 24, height: 24)),
        ),
      ),
    );
  }
}
