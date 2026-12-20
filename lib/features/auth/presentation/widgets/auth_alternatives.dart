import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../domain/auth_user.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_form_cubits.dart';
import 'or_divider.dart';
import '../../../../core/l10n/tr.dart';

/// Bottom of the sign in / sign up sheet: divider, Google button and the link
/// to the other form. On the web there is no Google button: google_sign_in
/// can't open its prompt from our own button there.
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
        if (!kIsWeb) const OrDivider(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            if (!kIsWeb)
              BlocProvider(
                create: (_) => GoogleSignInCubit(getIt()),
                child: BlocConsumer<GoogleSignInCubit, SubmitState<AuthUser?>>(
                  listener: (context, state) {
                    final user = state.data;
                    if (state.status == SubmitStatus.success && user != null) {
                      context.read<AuthCubit>().signedIn(user);
                    }
                    if (state.status == SubmitStatus.failure) {
                      context.showMessage(state.error!);
                    }
                  },
                  builder: (context, state) => AppButton(
                    label: tr('Google хаягаар үргэлжлүүлэх'),
                    variant: AppButtonVariant.outlined,
                    loading: state.isLoading,
                    onPressed: context.read<GoogleSignInCubit>().submit,
                  ),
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
