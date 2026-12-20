import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../../auth/presentation/widgets/change_password_card.dart';
import '../../data/profile_repository.dart';
import '../cubit/profile_cubits.dart';
import '../widgets/success_dialog.dart';
import '../../../../core/l10n/tr.dart';

/// "Нууц үг солих" for a signed-in user (asks for the current password).
class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileActionCubit<void>(),
      child: BlocConsumer<ProfileActionCubit<void>, SubmitState<void>>(
        listener: (context, state) async {
          if (state.status == SubmitStatus.failure) {
            context.showMessage(state.error!);
          }
          if (state.status == SubmitStatus.success) {
            await showSuccessDialog(
              context,
              title: tr('Нууц үг амжилттай шинэчлэгдлээ!'),
              caption: tr('Бусад төхөөрөмж дээрх нэвтрэлт гарлаа.'),
            );
            if (context.mounted) context.pop();
          }
        },
        builder: (context, state) => Scaffold(
          body: Column(
            children: [
              AppBackBar(title: tr('Нууц үг солих'), compact: true),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xxl,
                  ),
                  child: FadeSlideIn(
                    child: ChangePasswordCard(
                      askCurrent: true,
                      loading: state.isLoading,
                      buttonLabel: tr('Өөрчлөлт хадгалах'),
                      onSubmit: (current, next) =>
                          context.read<ProfileActionCubit<void>>().submit(
                            () => getIt<ProfileRepository>().changePassword(
                              current: current!,
                              next: next,
                            ),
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
