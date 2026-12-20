import 'package:material_ui/material_ui.dart';

import '../../../../shared/motion/motion.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/cv_data.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/l10n/tr.dart';

/// Which CV sections the profile has filled ("Бүрэн") and which it lacks
/// ("Сайжруулах").
class CvChecklist extends StatelessWidget {
  const CvChecklist({super.key, required this.data});

  final CvData data;

  @override
  Widget build(BuildContext context) {
    final divider = BorderSide(color: AppColors.fgDisabled);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgBrandSecondary,
        border: Border.all(color: AppColors.fgDisabled, width: 2),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        spacing: 14,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(border: Border(bottom: divider)),
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.btnPrimary,
                    shape: BoxShape.circle,
                  ),
                  child: appSvg(AppAssets.checkWhite, width: 24, height: 24),
                ),
                Expanded(
                  child: Text(
                    tr('Профайлын бүрэн байдал'),
                    style: AppTextStyles.caption1Medium.copyWith(
                      color: AppColors.textBrandHover,
                    ),
                  ),
                ),
                CountUp(
                  value: data.completeCount,
                  format: (n) =>
                      tr('{0}/{1} хэсэг', [n.round(), CvSection.values.length]),
                  style: AppTextStyles.caption2Medium.copyWith(
                    color: AppColors.textBrandHover,
                  ),
                ),
              ],
            ),
          ),
          for (final (i, section) in CvSection.values.indexed)
            FadeSlideIn.staggered(
              index: i + 1,
              offset: const Offset(0, 8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(border: Border(bottom: divider)),
                child: Row(
                  spacing: AppSpacing.sm,
                  children: [
                    SizedBox(
                      width: 36,
                      height: 36,
                      child: Center(
                        child: appSvg(
                          data.isComplete(section)
                              ? AppAssets.checkBrand
                              : AppAssets.warningCircle,
                          width: 24,
                          height: 24,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        section.label,
                        style: AppTextStyles.caption1Medium.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                    Text(
                      data.isComplete(section) ? tr('Бүрэн') : tr('Сайжруулах'),
                      style: AppTextStyles.caption2Bold.copyWith(
                        color: data.isComplete(section)
                            ? AppColors.success
                            : AppColors.fgWarning,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
