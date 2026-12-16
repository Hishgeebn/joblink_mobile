import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

enum AppButtonVariant {
  /// Brand-filled, white text (most actions).
  primary,

  /// Light brand fill, dark text (onboarding).
  tonal,

  /// Brand outline and text (Google sign-in).
  outlined,
}

/// Full-width button ("buttons" in Figma).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.radius = AppRadius.sm,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final double radius;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final (background, side, style) = switch (variant) {
      AppButtonVariant.primary => (
        AppColors.btnPrimary,
        BorderSide.none,
        AppTextStyles.body1.copyWith(color: AppColors.bgPrimary),
      ),
      AppButtonVariant.tonal => (
        AppColors.actionBorderBrand,
        BorderSide.none,
        AppTextStyles.subheading3,
      ),
      AppButtonVariant.outlined => (
        Colors.transparent,
        const BorderSide(color: AppColors.strokePrimary),
        AppTextStyles.subheading3.copyWith(color: AppColors.textBrand),
      ),
    };
    final lineHeight = style.fontSize! * style.height!;

    return Opacity(
      opacity: onPressed == null && !loading ? 0.5 : 1,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: side,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: loading ? null : onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            // Centered, so a row can stretch buttons of different text sizes
            // to one height.
            child: Center(
              heightFactor: 1,
              child: SizedBox(
                width: double.infinity,
                height: lineHeight,
                child: Center(
                  child: loading
                      ? SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: style.color,
                          ),
                        )
                      : Text(label, style: style),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
