import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/feedback_card.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../../auth/presentation/widgets/change_password_card.dart';
import '../../data/profile_repository.dart';
import '../cubit/profile_cubits.dart';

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
            await showFeedbackDialog(
              context,
              title: 'Нууц үг амжилттай шинэчлэгдлээ!',
              caption: 'Бусад төхөөрөмж дээрх нэвтрэлт гарлаа.',
              buttonLabel: 'Дуусгах',
            );
            if (context.mounted) context.pop();
          }
        },
        builder: (context, state) => Scaffold(
          body: Column(
            children: [
              const AppBackBar(title: 'Нууц үг солих'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xxl,
                  ),
                  child: ChangePasswordCard(
                    askCurrent: true,
                    loading: state.isLoading,
                    buttonLabel: 'Өөрчлөлт хадгалах',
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
            ],
          ),
        ),
      ),
    );
  }
}
