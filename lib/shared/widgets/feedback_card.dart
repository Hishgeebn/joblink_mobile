import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_button.dart';

/// Success card with a check, title, caption and one button
/// ("Feedback Cards" in Figma).
class FeedbackCard extends StatelessWidget {
  const FeedbackCard({
    super.key,
    required this.title,
    required this.caption,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String title;
  final String caption;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        border: Border.all(color: AppColors.borderPrimary),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            offset: Offset(1, 1),
            blurRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xl,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lgWide),
            decoration: BoxDecoration(
              color: AppColors.bgSuccessPrimary,
              borderRadius: BorderRadius.circular(AppRadius.xxxl),
            ),
            child: SvgPicture.asset(AppAssets.check, width: 36, height: 36),
          ),
          Column(
            spacing: AppSpacing.xs,
            children: [
              Text(
                title,
                style: AppTextStyles.body1Bold,
                textAlign: TextAlign.center,
              ),
              Text(
                caption,
                style: AppTextStyles.caption1.copyWith(
                  color: AppColors.textTertiary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          AppButton(
            label: buttonLabel,
            onPressed: onPressed,
            radius: AppRadius.button,
          ),
        ],
      ),
    );
  }
}

/// Shows a [FeedbackCard] as a dialog the user must dismiss with its button.
Future<void> showFeedbackDialog(
  BuildContext context, {
  required String title,
  required String caption,
  required String buttonLabel,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: FeedbackCard(
        title: title,
        caption: caption,
        buttonLabel: buttonLabel,
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
    ),
  );
}
