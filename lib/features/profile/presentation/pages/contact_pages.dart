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
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/feedback_card.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../../auth/domain/auth_user.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/widgets/otp_code_input.dart';
import '../../data/profile_repository.dart';
import '../cubit/profile_cubits.dart';
import '../widgets/settings_widgets.dart';

/// A white card with one boxed field and a caption, then the button below
/// ("Утасны дугаар" / "И-мэйл").
class _SingleFieldForm extends StatelessWidget {
  const _SingleFieldForm({
    required this.fields,
    required this.caption,
    required this.button,
    required this.loading,
    required this.onSubmit,
    required this.formKey,
  });

  final List<Widget> fields;
  final String caption;
  final String button;
  final bool loading;
  final VoidCallback onSubmit;
  final GlobalKey<FormState> formKey;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.bgPrimary,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                ...fields,
                Text(caption, style: AppTextStyles.caption2),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: button, loading: loading, onPressed: onSubmit),
        ],
      ),
    );
  }
}

/// "Утасны дугаар": saves the phone. (There's no SMS service for a code.)
class PhonePage extends StatefulWidget {
  const PhonePage({super.key});

  @override
  State<PhonePage> createState() => _PhonePageState();
}

class _PhonePageState extends State<PhonePage> {
  final _formKey = GlobalKey<FormState>();
  late final _phone = TextEditingController(
    text: context.read<AuthCubit>().state.user?.phone,
  );

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileActionCubit<AuthUser>(),
      child: BlocConsumer<ProfileActionCubit<AuthUser>, SubmitState<AuthUser>>(
        listener: (context, state) async {
          if (state.status == SubmitStatus.failure) {
            context.showMessage(state.error!);
          }
          if (state.status == SubmitStatus.success) {
            context.read<AuthCubit>().updated(state.data!);
            await showFeedbackDialog(
              context,
              title: 'Утасны дугаар хадгалагдлаа',
              caption: 'Таны шинэ утасны дугаар бүртгэлд холбогдлоо.',
              buttonLabel: 'Дуусгах',
            );
            if (context.mounted) context.pop();
          }
        },
        builder: (context, state) => Scaffold(
          body: Column(
            children: [
              const AppBackBar(title: 'Утасны дугаар'),
              Expanded(
                child: _SingleFieldForm(
                  formKey: _formKey,
                  caption: 'Ажил олгогчид энэ дугаараар тантай холбогдоно.',
                  button: 'Хадгалах',
                  loading: state.isLoading,
                  onSubmit: () {
                    if (!_formKey.currentState!.validate()) return;
                    context.read<ProfileActionCubit<AuthUser>>().submit(
                      () => getIt<ProfileRepository>().savePhone(
                        _phone.text.trim(),
                      ),
                    );
                  },
                  fields: [
                    AppTextField(
                      label: 'Утасны дугаар өөрчлөх',
                      labelStyle: AppTextStyles.caption1Bold,
                      hint: 'Утасны дугаараа оруулна уу',
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      variant: AppTextFieldVariant.outlined,
                      fillColor: AppColors.bgSecondary,
                      validator: Validators.required(
                        'Утасны дугаараа оруулна уу.',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "И-мэйл": asks for the new address and the password, then a code.
class EmailPage extends StatefulWidget {
  const EmailPage({super.key});

  @override
  State<EmailPage> createState() => _EmailPageState();
}

class _EmailPageState extends State<EmailPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasPassword = context.select(
      (AuthCubit c) => c.state.user?.hasPassword ?? true,
    );
    return BlocProvider(
      create: (_) => ProfileActionCubit<void>(),
      child: BlocConsumer<ProfileActionCubit<void>, SubmitState<void>>(
        listener: (context, state) {
          if (state.status == SubmitStatus.failure) {
            context.showMessage(state.error!);
          }
          if (state.status == SubmitStatus.success) {
            context.pushReplacement(
              Routes.emailCode,
              extra: _email.text.trim().toLowerCase(),
            );
          }
        },
        builder: (context, state) => Scaffold(
          body: Column(
            children: [
              const AppBackBar(title: 'И-мэйл'),
              Expanded(
                child: hasPassword
                    ? _SingleFieldForm(
                        formKey: _formKey,
                        caption:
                            'Шинэ и-мэйл хаягт баталгаажуулах код илгээнэ.',
                        button: 'Баталгаажуулах',
                        loading: state.isLoading,
                        onSubmit: () {
                          if (!_formKey.currentState!.validate()) return;
                          context.read<ProfileActionCubit<void>>().submit(
                            () => getIt<ProfileRepository>().requestEmailChange(
                              newEmail: _email.text,
                              password: _password.text,
                            ),
                          );
                        },
                        fields: [
                          AppTextField(
                            label: 'Шинэ и-мэйл',
                            labelStyle: AppTextStyles.caption1Bold,
                            hint: 'И-мэйлээ оруулна уу',
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            variant: AppTextFieldVariant.outlined,
                            fillColor: AppColors.bgSecondary,
                            validator: Validators.email,
                          ),
                          AppTextField(
                            label: 'Одоогийн нууц үг',
                            labelStyle: AppTextStyles.caption1Bold,
                            hint: 'Нууц үгээ оруулна уу',
                            controller: _password,
                            password: true,
                            variant: AppTextFieldVariant.outlined,
                            fillColor: AppColors.bgSecondary,
                            validator: Validators.password,
                          ),
                        ],
                      )
                    : Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Text(
                          'Google-ээр нэвтэрдэг бүртгэлийн и-мэйлийг солихын тулд эхлээд нууц үг тохируулна уу '
                          '(Нэвтрэх → Forgot Your Password?).',
                          style: AppTextStyles.body2,
                          textAlign: TextAlign.center,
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

/// "E-Mail баталгаажуулах": the code sent to the new address.
class EmailCodePage extends StatefulWidget {
  const EmailCodePage({super.key, required this.email});

  final String email;

  @override
  State<EmailCodePage> createState() => _EmailCodePageState();
}

class _EmailCodePageState extends State<EmailCodePage> {
  String _code = '';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileActionCubit<AuthUser>(),
      child: BlocConsumer<ProfileActionCubit<AuthUser>, SubmitState<AuthUser>>(
        listener: (context, state) async {
          if (state.status == SubmitStatus.failure) {
            context.showMessage(state.error!);
          }
          if (state.status == SubmitStatus.success) {
            context.read<AuthCubit>().updated(state.data!);
            await showFeedbackDialog(
              context,
              title: 'И-мэйл амжилттай баталгаажлаа',
              caption: 'Цаашид ${widget.email} хаягаар нэвтэрнэ.',
              buttonLabel: 'Дуусгах',
            );
            if (context.mounted) context.pop();
          }
        },
        builder: (context, state) {
          void submit() {
            if (_code.length < 6) {
              context.showMessage('6 оронтой кодоо бүрэн оруулна уу.');
              return;
            }
            context.read<ProfileActionCubit<AuthUser>>().submit(
              () => getIt<ProfileRepository>().confirmEmailChange(_code),
            );
          }

          return Scaffold(
            body: Column(
              children: [
                const AppBackBar(title: 'E-Mail баталгаажуулах'),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xxxl,
                    ),
                    children: [
                      ScreenHeading(
                        icon: AppAssets.messageChat,
                        title: 'Баталгаажуулах код',
                        caption:
                            '${widget.email} хаяг руу илгээсэн 6 оронтой кодыг оруулна уу.',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      OtpCodeInput(
                        onChanged: (v) => _code = v,
                        onCompleted: (_) => submit(),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      // A new code needs the password again, so it's asked for on the
                      // previous screen.
                      TextButton(
                        onPressed: () => context.pushReplacement(Routes.email),
                        child: Text(
                          'Код ирээгүй юу? Дахин илгээх',
                          style: AppTextStyles.body2,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppButton(
                        label: 'Баталгаажуулах',
                        loading: state.isLoading,
                        onPressed: submit,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
