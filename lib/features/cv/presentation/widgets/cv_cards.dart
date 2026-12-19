import 'package:material_ui/material_ui.dart';

import '../../../../shared/motion/motion.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_svg.dart';

/// Icon, three lines of text and an arrow, in a bordered card
/// ("Interactive Card" on the CV start screen).
class CvOptionCard extends StatelessWidget {
  const CvOptionCard({
    super.key,
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.caption,
    required this.arrow,
    required this.onTap,
  });

  final String icon;
  final String eyebrow;
  final String title;
  final String caption;
  final String arrow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      child: Material(
        color: AppColors.bgPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: AppColors.strokePrimary, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 110,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                spacing: AppSpacing.lg,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: appSvg(icon, width: 24, height: 24),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          eyebrow,
                          style: AppTextStyles.caption2Bold.copyWith(
                            color: AppColors.textBrand,
                          ),
                        ),
                        Text(
                          title,
                          style: AppTextStyles.caption1.copyWith(
                            color: AppColors.textBrandHover,
                          ),
                        ),
                        Text(caption, style: AppTextStyles.caption2),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: appSvg(arrow, width: 24, height: 24),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Round icon badge, title and caption in a grey card (tips and the
/// "send to matching jobs" card).
class CvTipCard extends StatelessWidget {
  const CvTipCard({
    super.key,
    required this.icon,
    required this.iconBackground,
    required this.title,
    required this.caption,
    this.background,
    this.titleStyle,
    this.captionStyle,
    this.trailing,
    this.onTap,
  });

  final String icon;
  final Color iconBackground;
  final String title;
  final String caption;

  /// Defaults to the theme's card colour.
  final Color? background;
  final TextStyle? titleStyle;
  final TextStyle? captionStyle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      enabled: onTap != null,
      child: Material(
        color: background ?? AppColors.bgSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(
            color: onTap == null
                ? AppColors.fgDisabled
                : AppColors.textTertiary,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              spacing: AppSpacing.lg,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(AppRadius.button),
                  ),
                  child: appSvg(icon, width: 24, height: 24),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(title, style: titleStyle ?? AppTextStyles.caption1),
                      Text(
                        caption,
                        style: captionStyle ?? AppTextStyles.caption2,
                      ),
                    ],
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

/// Light-brand box with a 2px dashed border (the upload area).
class DashedBox extends StatelessWidget {
  const DashedBox({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        foregroundPainter: _DashedBorderPainter(),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xl,
          ),
          decoration: BoxDecoration(
            color: AppColors.bgBrandSecondary,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  static const _dash = 6.0;
  static const _gap = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.strokeHover
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(AppRadius.md),
    ).deflate(1);
    for (final metric in (Path()..addRRect(rect)).computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += _dash + _gap) {
        canvas.drawPath(metric.extractPath(d, d + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Small outlined button with an icon ("засах", "AI шинэчлэх").
class CvIconButton extends StatelessWidget {
  const CvIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        side: BorderSide(color: AppColors.strokePrimary),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              appSvg(icon, width: 24, height: 24),
              Text(
                label,
                style: AppTextStyles.body2.copyWith(
                  color: AppColors.textBrand,
                  height: 1.2,
                  letterSpacing: -0.07,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
