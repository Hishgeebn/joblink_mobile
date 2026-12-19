import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/status_tag.dart';
import '../../domain/application.dart';

/// "Идэвхтэй" in green while HR is still deciding, grey once it's closed.
class ApplicationStatusTag extends StatelessWidget {
  const ApplicationStatusTag({super.key, required this.application});

  final Application application;

  @override
  Widget build(BuildContext context) {
    final closed = application.isClosed;
    return StatusTag(
      label: application.statusLabel,
      color: closed ? AppColors.textSecondary : AppColors.successStrong,
      background: closed ? AppColors.bgSecondary : AppColors.bgSuccessPrimary,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      medium: true,
    );
  }
}

/// Brand text with the arrow ("View Application details", "Contact HR"):
/// outlined and full width, or bare.
class ArrowLinkButton extends StatelessWidget {
  const ArrowLinkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = true,
  });

  final String label;
  final VoidCallback onPressed;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: outlined ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSpacing.xs,
      children: [
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.body2.copyWith(
              color: AppColors.strokePrimary,
              height: 1.2,
              letterSpacing: -0.07,
            ),
          ),
        ),
        appSvg(AppAssets.arrowRightBrand, width: 24, height: 24),
      ],
    );
    return Pressable(
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: outlined
              ? BorderSide(color: AppColors.strokePrimary)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: outlined ? AppSpacing.lg : 0,
              vertical: AppSpacing.sm,
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}
