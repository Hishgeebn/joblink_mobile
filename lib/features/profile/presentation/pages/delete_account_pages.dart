import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../data/profile_repository.dart';
import '../cubit/profile_cubits.dart';
import '../widgets/settings_widgets.dart';
import '../../../../shared/widgets/radio_dot.dart';
import '../../../../core/l10n/tr.dart';

const _reasons = [
  ('not_using', 'Апп ашиглахаа больсон'),
  ('other_account', 'Өөр аккаунт ашиглаж байгаа'),
  ('other', 'Бусад шалтгаан'),
];

/// "Бүртгэл устгах": what goes, a warning and an optional reason.
class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  String _reason = '';

  @override
  Widget build(BuildContext context) {
    final check = appSvg(AppAssets.checkError, width: 24, height: 24);
    return Scaffold(
      body: Column(
        children: [
          AppBackBar(title: tr('Бүртгэл устгах'), compact: true),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xxxl,
              ),
              children: staggered([
                ScreenHeading(
                  icon: AppAssets.userMinus,
                  title: tr('Та бүртгэлээ устгах гэж байна'),
                  caption: tr(
                    'Таны аккаунт болон түүнтэй холбоотой мэдээлэл устах болно.',
                  ),
                  danger: true,
                ),
                const SizedBox(height: AppSpacing.md),
                SettingsCard(
                  title: tr('Устгагдах мэдээлэл'),
                  gap: AppSpacing.lgWide,
                  children: [
                    InfoRow(
                      icon: AppAssets.userError,
                      title: tr('Хувийн мэдээлэл'),
                      caption: tr('Нэр, овог, холбоо барих мэдээлэл'),
                      trailing: check,
                    ),
                    InfoRow(
                      icon: AppAssets.cvDocumentError,
                      title: tr('Миний CV'),
                      caption: tr('Үүсгэсэн CV болон профайлын мэдээлэл'),
                      trailing: check,
                    ),
                    InfoRow(
                      icon: AppAssets.settingsError,
                      title: tr('Бүртгэлийн мэдээлэл'),
                      caption: tr('Аккаунтын тохиргоо'),
                      trailing: check,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgErrorPrimary,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.sm,
                    children: [
                      Row(
                        spacing: 10,
                        children: [
                          appSvg(AppAssets.warningError, width: 24, height: 24),
                          Text(
                            tr('Анхааруулга'),
                            style: AppTextStyles.caption1.copyWith(
                              color: AppColors.error,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        tr(
                          'Бүртгэл устгасны дараа таны мэдээлэлд хандах боломжгүй болно. Илгээсэн анкетууд ажил олгогчдод харагдахаа болино.',
                        ),
                        style: AppTextStyles.caption1.copyWith(
                          color: AppColors.error,
                          height: 14 / 12,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SettingsCard(
                  title: tr('Та яагаад бүртгэлээ устгах гэж байна вэ?'),
                  gap: AppSpacing.lgWide,
                  children: [
                    for (final (value, label) in _reasons)
                      Pressable(
                        scale: 0.98,
                        haptic: true,
                        onTap: () => setState(() => _reason = value),
                        child: Row(
                          spacing: AppSpacing.sm,
                          children: [
                            RadioDot(selected: _reason == value),
                            Expanded(
                              child: Text(
                                tr(label),
                                style: AppTextStyles.caption1Bold.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgPrimary,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 36,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            tr('Бүртгэлээ устгахдаа итгэлтэй байна уу?'),
                            style: AppTextStyles.caption1Medium,
                          ),
                        ),
                      ),
                      Pressable(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () => context.push(
                              Routes.deleteAccountConfirm,
                              extra: _reason,
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.error),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm,
                                ),
                              ),
                            ),
                            child: Text(
                              tr('Бүртгэл устгах'),
                              style: AppTextStyles.body1Bold.copyWith(
                                color: AppColors.error,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 34,
                        child: Center(
                          child: Text(
                            tr(
                              'Энэ үйлдлийг үргэлжлүүлэхийн өмнө дахин баталгаажуулна.',
                            ),
                            style: AppTextStyles.caption2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Устгах хүсэлт баталгаажуулах": the password (or, for Google accounts,
/// the email) and the final button.
class DeleteAccountConfirmPage extends StatefulWidget {
  const DeleteAccountConfirmPage({super.key, this.reason = ''});

  final String reason;

  @override
  State<DeleteAccountConfirmPage> createState() =>
      _DeleteAccountConfirmPageState();
}

class _DeleteAccountConfirmPageState extends State<DeleteAccountConfirmPage> {
  final _formKey = GlobalKey<FormState>();
  final _secret = TextEditingController();

  @override
  void dispose() {
    _secret.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthCubit>().state.user;
    final hasPassword = user?.hasPassword ?? true;
    return BlocProvider(
      create: (_) => ProfileActionCubit<void>(),
      child: BlocConsumer<ProfileActionCubit<void>, SubmitState<void>>(
        listener: (context, state) {
          if (state.status == SubmitStatus.failure) {
            context.showMessage(state.error!);
          }
          if (state.status == SubmitStatus.success) {
            context.read<AuthCubit>().sessionExpired();
            context.showMessage(tr('Таны бүртгэл устгагдлаа.'));
          }
        },
        builder: (context, state) => Scaffold(
          body: Column(
            children: [
              AppBackBar(
                title: tr('Устгах хүсэлт баталгаажуулах'),
                compact: true,
              ),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.xxxl,
                    ),
                    children: staggered([
                      ScreenHeading(
                        icon: AppAssets.lockError,
                        title: tr('Та итгэлтэй байна уу?'),
                        caption: hasPassword
                            ? tr(
                                'Бүртгэлээ устгахын тулд нууц үгээ оруулж баталгаажуулна уу.',
                              )
                            : tr(
                                'Бүртгэлээ устгахын тулд и-мэйл хаягаа бичиж баталгаажуулна уу.',
                              ),
                        danger: true,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.lg,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bgPrimary,
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.md,
                          children: [
                            AppTextField(
                              label: hasPassword ? tr('Нууц үг') : tr('И-мэйл'),
                              hint: hasPassword
                                  ? tr('Нууц үгээ оруулна уу')
                                  : user?.email,
                              controller: _secret,
                              password: hasPassword,
                              variant: AppTextFieldVariant.outlined,
                              validator: (v) =>
                                  (v ?? '').isEmpty ? tr('Бөглөнө үү.') : null,
                            ),
                            SizedBox(
                              height: 48,
                              child: FilledButton(
                                onPressed: state.isLoading
                                    ? null
                                    : () {
                                        if (!_formKey.currentState!
                                            .validate()) {
                                          return;
                                        }
                                        context
                                            .read<ProfileActionCubit<void>>()
                                            .submit(
                                              () => getIt<ProfileRepository>()
                                                  .deleteAccount(
                                                    password: hasPassword
                                                        ? _secret.text
                                                        : '',
                                                    confirm: hasPassword
                                                        ? ''
                                                        : _secret.text.trim(),
                                                    reason: widget.reason,
                                                  ),
                                            );
                                      },
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.error,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.sm,
                                    ),
                                  ),
                                ),
                                child: FadeSwitcher(
                                  alignment: Alignment.center,
                                  child: state.isLoading
                                      ? const SizedBox.square(
                                          key: ValueKey('loading'),
                                          dimension: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          tr('Бүртгэл устгах'),
                                          style: AppTextStyles.body1Bold
                                              .copyWith(color: Colors.white),
                                        ),
                                ),
                              ),
                            ),
                            Center(
                              child: Text(
                                tr('Энэ үйлдлийг буцаах боломжгүй.'),
                                style: AppTextStyles.caption2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ]),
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
