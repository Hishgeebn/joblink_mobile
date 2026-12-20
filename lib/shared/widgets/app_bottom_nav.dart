import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_svg.dart';
import '../motion/motion.dart';
import '../../core/l10n/tr.dart';

/// The five-tab bar under the main screens ("Navigation Bar").
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _items = [
    (AppAssets.navHome, 'Нүүр'),
    (AppAssets.navJobs, 'Ажил хайх'),
    (AppAssets.navSaved, 'Хадгалсан'),
    (AppAssets.navNotifications, 'Мэдэгдэл'),
    (AppAssets.navProfile, 'Профайл'),
  ];

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.bgPrimary,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.s6,
          ),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: _NavItem(
                    icon: _items[i].$1,
                    label: tr(_items[i].$2),
                    selected: i == shell.currentIndex,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      shell.goBranch(
                        i,
                        initialLocation: i == shell.currentIndex,
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconColor = selected
        ? AppColors.textBrandStrong
        : AppColors.fgTextPrimary;
    return Semantics(
      selected: selected,
      button: true,
      child: InkResponse(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.sm,
            children: [
              PopOnChange(
                // Pops when this tab becomes the selected one.
                trigger: selected ? 1 : 0,
                scale: selected ? 1.18 : 1,
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: iconColor),
                  duration: Motion.medium,
                  builder: (_, color, _) => appSvg(
                    icon,
                    width: 24,
                    height: 24,
                    colorFilter: ColorFilter.mode(
                      color ?? iconColor,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              AnimatedDefaultTextStyle(
                duration: Motion.medium,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: selected
                      ? AppColors.textBrand
                      : AppColors.fgTextPrimary,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
