import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../domain/auth_user.dart';
import '../cubit/auth_form_cubits.dart';
import '../widgets/otp_code_input.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/l10n/tr.dart';

/// Enter the 6-digit code emailed for a password reset ("OTP(E-mail)").
class VerifyCodePage extends StatelessWidget {
  const VerifyCodePage({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VerifyCodeCubit(getIt(), email: email),
      child: const _VerifyCodeView(),
    );
  }
}

class _VerifyCodeView extends StatefulWidget {
  const _VerifyCodeView();

  @override
  State<_VerifyCodeView> createState() => _VerifyCodeViewState();
}

class _VerifyCodeViewState extends State<_VerifyCodeView> {
  static const _length = 6;
  String _code = '';

  void _submit() {
    if (_code.length < _length) {
      context.showMessage(tr('6 оронтой кодоо бүрэн оруулна уу.'));
      return;
    }
    context.read<VerifyCodeCubit>().submit(_code);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<VerifyCodeCubit>();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemOverlay,
      child: Scaffold(
        body: Column(
          children: [
            AppBackBar(title: tr('И-Мэйл баталгаажуулах'), compact: true),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xxxl,
                ),
                child: BlocConsumer<VerifyCodeCubit, SubmitState<ResetToken>>(
                  listener: (context, state) {
                    if (state.status == SubmitStatus.success) {
                      context.pushReplacement(
                        Routes.resetPassword,
                        extra: state.data,
                      );
                    }
                    if (state.status == SubmitStatus.failure) {
                      context.showMessage(state.error!);
                    }
                  },
                  builder: (context, state) => Column(
                    spacing: AppSpacing.md,
                    children: [
                      FadeSlideIn(
                        offset: Offset.zero,
                        scale: 0.6,
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          decoration: BoxDecoration(
                            color: AppColors.bgBrandSecondary,
                            borderRadius: BorderRadius.circular(AppRadius.xxl),
                          ),
                          child: appSvg(
                            AppAssets.messageChat,
                            width: 32,
                            height: 32,
                          ),
                        ),
                      ),
                      FadeSlideIn.staggered(
                        index: 1,
                        child: Text(
                          tr('Баталгаажуулах код'),
                          style: AppTextStyles.h5,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      FadeSlideIn.staggered(
                        index: 2,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 48),
                          child: Text(
                            tr(
                              '{0} хаягт илгээсэн 6 оронтой кодыг оруулна уу.',
                              [cubit.email],
                            ),
                            style: AppTextStyles.caption1.copyWith(
                              color: AppColors.textTertiary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      FadeSlideIn.staggered(
                        index: 3,
                        child: Column(
                          spacing: AppSpacing.md,
                          children: [
                            OtpCodeInput(
                              length: _length,
                              onChanged: (v) => _code = v,
                              onCompleted: (_) => _submit(),
                            ),
                            ResendCodeRow(
                              onResend: () {
                                cubit.resend();
                                context.showMessage(tr('Код дахин илгээлээ.'));
                              },
                            ),
                          ],
                        ),
                      ),
                      FadeSlideIn.staggered(
                        index: 4,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                          ),
                          child: AppButton(
                            label: tr('Баталгаажуулах'),
                            loading: state.isLoading,
                            onPressed: _submit,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
