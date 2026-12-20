import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../cubit/auth_form_cubits.dart';
import '../../../../core/l10n/tr.dart';

/// Asks for the account's email and sends a reset code.
/// Completes with that email once the code is sent, or null if dismissed.
Future<String?> showForgotPasswordSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.bgPrimary,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (_) => BlocProvider(
      create: (_) => RequestResetCubit(getIt()),
      child: const _ForgotPasswordForm(),
    ),
  );
}

class _ForgotPasswordForm extends StatefulWidget {
  const _ForgotPasswordForm();

  @override
  State<_ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<_ForgotPasswordForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<RequestResetCubit>().submit(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RequestResetCubit, SubmitState<String>>(
      listener: (context, state) {
        if (state.status == SubmitStatus.success) {
          Navigator.of(context).pop(state.data);
        }
        if (state.status == SubmitStatus.failure) {
          context.showMessage(state.error!);
        }
      },
      builder: (context, state) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lgWide,
          AppSpacing.lg,
          AppSpacing.lgWide + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          top: false,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.xs,
                  children: [
                    AppTextField(
                      label: tr('Нууц үгээ мартсан уу?'),
                      labelStyle: AppTextStyles.body2Bold,
                      hint: tr('И-мэйл хаягаа оруулна уу'),
                      hintStyle: AppTextStyles.caption2,
                      variant: AppTextFieldVariant.outlined,
                      fillColor: AppColors.bgSecondary,
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.send,
                      validator: Validators.email,
                      onSubmitted: (_) => _submit(),
                    ),
                    Text(
                      tr(
                        'Бүртгэлтэй и-мэйл хаягаа оруулна уу. Бид танд баталгаажуулах код илгээнэ.',
                      ),
                      style: AppTextStyles.caption2,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
                AppButton(
                  label: tr('Код Илгээх'),
                  radius: AppRadius.button,
                  loading: state.isLoading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
