import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/cv_data.dart';

/// Which CV sections the profile has filled ("Бүрэн") and which it lacks
/// ("Сайжруулах").
class CvChecklist extends StatelessWidget {
  const CvChecklist({super.key, required this.data});

  final CvData data;

  @override
  Widget build(BuildContext context) {
    const divider = BorderSide(color: AppColors.fgDisabled);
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
            decoration: const BoxDecoration(border: Border(bottom: divider)),
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.btnPrimary,
                    shape: BoxShape.circle,
                  ),
                  child: SvgPicture.asset(
                    AppAssets.checkWhite,
                    width: 24,
                    height: 24,
                  ),
                ),
                Expanded(
                  child: Text(
                    'Профайлын бүрэн байдал',
                    style: AppTextStyles.caption1Medium.copyWith(
                      color: AppColors.textBrandHover,
                    ),
                  ),
                ),
                Text(
                  '${data.completeCount}/${CvSection.values.length} хэсэг',
                  style: AppTextStyles.caption2Medium.copyWith(
                    color: AppColors.textBrandHover,
                  ),
                ),
              ],
            ),
          ),
          for (final section in CvSection.values)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xs,
              ),
              decoration: const BoxDecoration(border: Border(bottom: divider)),
              child: Row(
                spacing: AppSpacing.sm,
                children: [
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: Center(
                      child: SvgPicture.asset(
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
                    data.isComplete(section) ? 'Бүрэн' : 'Сайжруулах',
                    style: AppTextStyles.caption2Bold.copyWith(
                      color: data.isComplete(section)
                          ? AppColors.success
                          : AppColors.fgWarning,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
