import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/snackbars.dart';
import 'or_divider.dart';

/// Bottom of the sign in / sign up sheet: divider, Google button and the link
/// to the other form.
class AuthAlternatives extends StatelessWidget {
  const AuthAlternatives({
    super.key,
    required this.question,
    required this.action,
    required this.onAction,
  });

  final String question;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        const OrDivider(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            AppButton(
              label: 'Google хаягаар үргэлжлүүлэх',
              variant: AppButtonVariant.outlined,
              // The API has no Google sign-in yet.
              onPressed: () => context.showMessage(
                'Google-ээр нэвтрэх боломж удахгүй нэмэгдэнэ.',
              ),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                Text(
                  question,
                  style: AppTextStyles.caption1.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
                GestureDetector(
                  onTap: onAction,
                  child: Text(
                    action,
                    style: AppTextStyles.caption1.copyWith(
                      color: AppColors.textBrand,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
