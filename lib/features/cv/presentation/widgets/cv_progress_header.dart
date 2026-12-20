import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/l10n/tr.dart';

/// "CV ҮҮСГЭХ  n/7" with a thin progress bar. The practice interview uses it
/// too, with its own [label].
class CvProgressHeader extends StatelessWidget {
  const CvProgressHeader({
    super.key,
    required this.step,
    this.total = 7,
    this.label,
  });

  final int step;
  final int total;

  /// Defaults to "CV ҮҮСГЭХ".
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.s6,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label ?? tr('CV ҮҮСГЭХ'),
              style: AppTextStyles.caption2Medium.copyWith(
                color: AppColors.onSurface,
              ),
            ),
            Text(
              '$step/$total',
              style: AppTextStyles.caption2Medium.copyWith(
                color: AppColors.textBrandHover,
              ),
            ),
          ],
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: step / total),
            duration: const Duration(milliseconds: 300),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 4,
              backgroundColor: AppColors.fgSecondaryHover,
              color: AppColors.btnPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
