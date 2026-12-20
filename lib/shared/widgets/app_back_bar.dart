import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_svg.dart';
import '../../core/l10n/tr.dart';

/// White top bar with a back arrow and a title. Paints behind the status bar.
///
/// The design has two: the page bar (58px, 20px title right after the
/// arrow's 44px box) and, on the verification and password forms, a compact
/// one (60px, 16px title 12px after the arrow).
class AppBackBar extends StatelessWidget {
  const AppBackBar({
    super.key,
    required this.title,
    this.onBack,
    this.showBack = true,
    this.compact = false,
    this.trailing,
  });

  final String title;

  /// Defaults to popping the current route.
  final VoidCallback? onBack;

  /// Off on tab roots, which have nowhere to go back to.
  final bool showBack;

  /// The forms' bar: smaller title, more padding.
  final bool compact;

  /// An action at the end of the bar (e.g. "Дуусгах").
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.bgPrimary,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: compact ? 60 : 58,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? AppSpacing.md : AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              spacing: compact ? AppSpacing.md : 0,
              children: [
                if (showBack)
                  SizedBox.square(
                    dimension: 44,
                    child: IconButton(
                      onPressed: onBack ?? () => context.pop(),
                      padding: EdgeInsets.zero,
                      tooltip: tr('Буцах'),
                      icon: appSvg(AppAssets.arrowLeft, width: 24, height: 24),
                    ),
                  ),
                Expanded(
                  child: Text(
                    title,
                    style: compact ? AppTextStyles.body1Bold : AppTextStyles.h6,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
