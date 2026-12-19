import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_svg.dart';
import '../../core/theme/app_text_styles.dart';
import '../motion/motion.dart';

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
    this.trailingIcon,
    this.bold = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final double radius;
  final bool loading;

  /// SVG asset after the label, e.g. an arrow ("Дутуу асуулт нөхөх →").
  final String? trailingIcon;

  /// Bold label: the design's in-card actions ("Хүсэлт илгээх"); the auth
  /// screens use the regular weight.
  final bool bold;

  @override
  Widget build(BuildContext context) {
    var (background, side, style) = switch (variant) {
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
        BorderSide(color: AppColors.strokePrimary),
        AppTextStyles.subheading3.copyWith(color: AppColors.textBrand),
      ),
    };
    if (bold) style = style.copyWith(fontWeight: FontWeight.w700);
    final lineHeight = style.fontSize! * style.height!;

    final enabled = onPressed != null && !loading;
    return AnimatedOpacity(
      opacity: onPressed == null && !loading ? 0.5 : 1,
      duration: Motion.fast,
      child: Pressable(
        enabled: enabled,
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
                    child: AnimatedSwitcher(
                      duration: Motion.fast,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween(begin: 0.8, end: 1.0).animate(animation),
                          child: child,
                        ),
                      ),
                      child: loading
                          ? SizedBox.square(
                              key: const ValueKey('loading'),
                              dimension: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: style.color,
                              ),
                            )
                          : Row(
                              key: ValueKey(label),
                              mainAxisSize: MainAxisSize.min,
                              spacing: AppSpacing.sm,
                              children: [
                                Text(label, style: style),
                                if (trailingIcon case final icon?)
                                  appSvg(icon, width: 20, height: 20),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
