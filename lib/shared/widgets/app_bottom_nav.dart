import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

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
                  child: InkResponse(
                    onTap: () => shell.goBranch(
                      i,
                      initialLocation: i == shell.currentIndex,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: AppSpacing.sm,
                        children: [
                          SvgPicture.asset(
                            _items[i].$1,
                            width: 24,
                            height: 24,
                            colorFilter: ColorFilter.mode(
                              i == shell.currentIndex
                                  ? AppColors.textBrandStrong
                                  : AppColors.fgTextPrimary,
                              BlendMode.srcIn,
                            ),
                          ),
                          Text(
                            _items[i].$2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: i == shell.currentIndex
                                  ? AppColors.textBrand
                                  : AppColors.fgTextPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
