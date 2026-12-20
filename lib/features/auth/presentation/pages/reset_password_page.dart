import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/feedback_card.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../domain/auth_user.dart';
import '../cubit/auth_form_cubits.dart';
import '../widgets/change_password_card.dart';
import '../../../../core/l10n/tr.dart';

/// Set a new password after the emailed code checked out.
class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({super.key, required this.reset});

  final ResetToken reset;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ResetPasswordCubit(getIt(), reset: reset),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppTheme.systemOverlay,
        child: Scaffold(
          body: Column(
            children: [
              AppBackBar(title: tr('Нууц үг солих'), compact: true),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xxl,
                  ),
                  child: BlocConsumer<ResetPasswordCubit, SubmitState<void>>(
                    listener: (context, state) async {
                      if (state.status == SubmitStatus.failure) {
                        context.showMessage(state.error!);
                      }
                      if (state.status == SubmitStatus.success) {
                        await showFeedbackDialog(
                          context,
                          title: tr('Нууц үг амжилттай шинэчлэгдлээ!'),
                          caption: tr(
                            'Та шинэ нууц үгээрээ нэвтрэх боломжтой боллоо.',
                          ),
                          buttonLabel: tr('Дуусгах'),
                        );
                        if (context.mounted) context.go(Routes.signIn);
                      }
                    },
                    builder: (context, state) => FadeSlideIn(
                      child: ChangePasswordCard(
                        loading: state.isLoading,
                        onSubmit: (_, password) =>
                            context.read<ResetPasswordCubit>().submit(password),
                      ),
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
}
