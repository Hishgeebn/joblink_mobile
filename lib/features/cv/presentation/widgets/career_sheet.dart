import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/motion/motion.dart';
import '../../domain/cv_data.dart';
import '../../../../shared/widgets/radio_dot.dart';
import '../../../../core/l10n/tr.dart';

const careerFields = [
  'Бизнес, удирдлага',
  'Борлуулалт, маркетинг, үйлчилгээ',
  'Санхүү, эдийн засаг, хууль',
  'Мэдээллийн технологи, инженерчлэл',
  'Үйлдвэрлэл, барилга, уул уурхай, логистик',
  'Боловсрол, эрүүл мэнд, нийгмийн үйлчилгээ',
];

/// Bottom sheet listing the broader career fields ("Бусад").
Future<String?> showCareerSheet(BuildContext context, {String? selected}) =>
    _showOptionSheet(
      context,
      options: [for (final f in careerFields) (f, tr(f))],
      selected: selected,
    );

/// Bottom sheet listing [educationLevels]; returns the API key.
Future<String?> showEducationLevelSheet(
  BuildContext context, {
  String? selected,
}) => _showOptionSheet(
  context,
  options: [for (final e in educationLevels.entries) (e.key, e.value)],
  selected: selected,
);

/// Handle, then a row with a radio per option ("Language Selection").
Future<String?> _showOptionSheet(
  BuildContext context, {
  required List<(String, String)> options,
  String? selected,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.bgPrimary,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (context) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            Container(
              width: 51,
              height: 6,
              decoration: BoxDecoration(
                color: AppColors.sheetHandle,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            for (final (i, (value, label)) in options.indexed)
              FadeSlideIn.staggered(
                index: i,
                offset: const Offset(0, 8),
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(value),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: AppColors.borderPrimary),
                      ),
                    ),
                    child: Row(
                      spacing: AppSpacing.md,
                      children: [
                        Expanded(
                          child: Text(
                            label,
                            style: AppTextStyles.caption1Medium.copyWith(
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                        RadioDot(selected: value == selected),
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
