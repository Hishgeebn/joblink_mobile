import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../../auth/domain/auth_user.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/widgets/otp_code_input.dart';
import '../../data/profile_repository.dart';
import '../cubit/profile_cubits.dart';
import '../widgets/settings_widgets.dart';
import '../widgets/success_dialog.dart';
import '../../../../core/l10n/tr.dart';

/// A white card with the boxed field(s) and a caption, then the button below
/// ("Утасны дугаар" / "И-мэйл").
class _SingleFieldForm extends StatelessWidget {
  const _SingleFieldForm({
    super.key,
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

  /// Null while there's nothing to submit.
  final VoidCallback? onSubmit;
  final GlobalKey<FormState> formKey;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: staggered([
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.lgWide,
            ),
            decoration: BoxDecoration(
              color: AppColors.bgPrimary,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xs,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.md,
                  children: fields,
                ),
                Text(
                  caption,
                  style: AppTextStyles.caption2.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: AppButton(
              label: button,
              loading: loading,
              onPressed: onSubmit,
            ),
          ),
        ]),
      ),
    );
  }
}

/// Field label and hint as the contact screens draw them.
TextStyle get _label => AppTextStyles.body2Bold;
TextStyle get _hint =>
    AppTextStyles.caption1.copyWith(color: AppColors.textTertiary);

/// "Утасны дугаар": saves the phone. (There's no SMS service for a code, so
/// the design's verification step is skipped.)
class PhonePage extends StatefulWidget {
  const PhonePage({super.key});

  @override
  State<PhonePage> createState() => _PhonePageState();
}

class _PhonePageState extends State<PhonePage> {
  static final _phonePattern = RegExp(r'^\+?[\d\s-]{6,20}$');

  final _formKey = GlobalKey<FormState>();
  late final _saved = context.read<AuthCubit>().state.user?.phone ?? '';
  late final _phone = TextEditingController(text: _saved)
    ..addListener(() => setState(() {}));

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final changed = _phone.text.trim() != _saved;
    return BlocProvider(
      create: (_) => ProfileActionCubit<AuthUser>(),
      child: BlocConsumer<ProfileActionCubit<AuthUser>, SubmitState<AuthUser>>(
        listener: (context, state) async {
          if (state.status == SubmitStatus.failure) {
            context.showMessage(state.error!);
          }
          if (state.status == SubmitStatus.success) {
            context.read<AuthCubit>().updated(state.data!);
            await showSuccessDialog(
              context,
              title: tr('Утасны дугаар хадгалагдлаа'),
              caption: tr(
                'Таны шинэ утасны дугаар бүртгэлд амжилттай холбогдлоо.',
              ),
            );
            if (context.mounted) context.pop();
          }
        },
        builder: (context, state) => Scaffold(
          body: Column(
            children: [
              AppBackBar(title: tr('Утасны Дугаар')),
              Expanded(
                child: _SingleFieldForm(
                  formKey: _formKey,
                  caption: tr('Ажил олгогчид энэ дугаараар тантай холбогдоно.'),
                  button: tr('Хадгалах'),
                  loading: state.isLoading,
                  onSubmit: !changed
                      ? null
                      : () {
                          if (!_formKey.currentState!.validate()) return;
                          FocusScope.of(context).unfocus();
                          context.read<ProfileActionCubit<AuthUser>>().submit(
                            () => getIt<ProfileRepository>().savePhone(
                              _phone.text.trim(),
                            ),
                          );
                        },
                  fields: [
                    AppTextField(
                      label: tr('Утасны дугаар өөрчлөх'),
                      labelStyle: _label,
                      hint: tr('Утасны дугаараа оруулна уу'),
                      hintStyle: _hint,
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      variant: AppTextFieldVariant.outlined,
                      fillColor: AppColors.bgSecondary,
                      validator: (v) {
                        final value = (v ?? '').trim();
                        if (value.isEmpty) {
                          return tr('Утасны дугаараа оруулна уу.');
                        }
                        if (!_phonePattern.hasMatch(value)) {
                          return tr('Утасны дугаар буруу байна.');
                        }
                        return null;
                      },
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

/// "И-мэйл": asks for the new address and the password, then the code sent
/// there ("E-Mail баталгаажуулах") on the same screen, so a new code can be
/// asked for without typing the password again.
class EmailPage extends StatefulWidget {
  const EmailPage({super.key});

  @override
  State<EmailPage> createState() => _EmailPageState();
}

class _EmailPageState extends State<EmailPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  /// Where the code went; null while on the form.
  String? _sentTo;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _resend() async {
    try {
      await getIt<ProfileRepository>().requestEmailChange(
        newEmail: _sentTo!,
        password: _password.text,
      );
      if (mounted) context.showMessage(tr('Код дахин илгээлээ.'));
    } catch (e) {
      if (mounted) context.showMessage(ApiException.from(e).message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPassword = context.select(
      (AuthCubit c) => c.state.user?.hasPassword ?? true,
    );
    final sentTo = _sentTo;
    return BlocProvider(
      create: (_) => ProfileActionCubit<void>(),
      child: BlocConsumer<ProfileActionCubit<void>, SubmitState<void>>(
        listener: (context, state) {
          if (state.status == SubmitStatus.failure) {
            context.showMessage(state.error!);
          }
          if (state.status == SubmitStatus.success) {
            setState(() => _sentTo = _email.text.trim().toLowerCase());
          }
        },
        builder: (context, state) => PopScope(
          // Back from the code goes back to the form, not out.
          canPop: sentTo == null,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) setState(() => _sentTo = null);
          },
          child: Scaffold(
            body: Column(
              children: [
                AppBackBar(
                  title: sentTo == null
                      ? tr('И-Мэйл')
                      : tr('E-Mail баталгаажуулах'),
                  compact: sentTo != null,
                  onBack: sentTo == null
                      ? null
                      : () => setState(() => _sentTo = null),
                ),
                Expanded(
                  child: FadeSwitcher(
                    child: sentTo != null
                        ? _EmailCodeStep(
                            key: ValueKey(sentTo),
                            email: sentTo,
                            onResend: _resend,
                          )
                        : hasPassword
                        ? _SingleFieldForm(
                            key: const ValueKey('form'),
                            formKey: _formKey,
                            caption: tr(
                              'Таны и-мэйлийг баталгаажуулах код илгээнэ.',
                            ),
                            button: tr('Баталгаажуулах'),
                            loading: state.isLoading,
                            onSubmit: () {
                              if (!_formKey.currentState!.validate()) return;
                              FocusScope.of(context).unfocus();
                              context.read<ProfileActionCubit<void>>().submit(
                                () => getIt<ProfileRepository>()
                                    .requestEmailChange(
                                      newEmail: _email.text,
                                      password: _password.text,
                                    ),
                              );
                            },
                            fields: [
                              AppTextField(
                                label: tr('И-Мэйл'),
                                labelStyle: _label,
                                hint: tr('И-Мэйлээ оруулна уу'),
                                hintStyle: _hint,
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                variant: AppTextFieldVariant.outlined,
                                fillColor: AppColors.bgSecondary,
                                validator: Validators.email,
                              ),
                              // The API wants the current password for this.
                              AppTextField(
                                label: tr('Одоогийн нууц үг'),
                                labelStyle: _label,
                                hint: tr('Нууц үгээ оруулна уу'),
                                hintStyle: _hint,
                                controller: _password,
                                password: true,
                                variant: AppTextFieldVariant.outlined,
                                fillColor: AppColors.bgSecondary,
                                validator: Validators.password,
                              ),
                            ],
                          )
                        : Padding(
                            key: const ValueKey('google'),
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            child: Text(
                              tr(
                                'Google-ээр нэвтэрдэг бүртгэлийн и-мэйлийг солихын тулд эхлээд нууц үг тохируулна уу (Нэвтрэх → Forgot Your Password?).',
                              ),
                              style: AppTextStyles.body2,
                              textAlign: TextAlign.center,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "E-Mail баталгаажуулах" reached on its own (a link with the address):
/// there's no password here, so a new code means going back to the form.
class EmailCodePage extends StatelessWidget {
  const EmailCodePage({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBackBar(title: tr('E-Mail баталгаажуулах'), compact: true),
          Expanded(
            child: _EmailCodeStep(
              email: email,
              onResend: () => context.pushReplacement(Routes.email),
            ),
          ),
        ],
      ),
    );
  }
}

/// The six-digit code sent to [email], with a timed resend.
class _EmailCodeStep extends StatefulWidget {
  const _EmailCodeStep({
    super.key,
    required this.email,
    required this.onResend,
  });

  final String email;
  final VoidCallback onResend;

  @override
  State<_EmailCodeStep> createState() => _EmailCodeStepState();
}

class _EmailCodeStepState extends State<_EmailCodeStep> {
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
            await showSuccessDialog(
              context,
              title: tr('И-мэйл амжилттай баталгаажлаа'),
              caption: tr('Цаашид {0} хаягаар нэвтэрнэ.', [widget.email]),
            );
            if (context.mounted) context.pop();
          }
        },
        builder: (context, state) {
          void submit() {
            if (_code.length < 6) {
              context.showMessage(tr('6 оронтой кодоо бүрэн оруулна уу.'));
              return;
            }
            context.read<ProfileActionCubit<AuthUser>>().submit(
              () => getIt<ProfileRepository>().confirmEmailChange(_code),
            );
          }

          return ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xxxl,
            ),
            children: [
              ScreenHeading(
                icon: AppAssets.messageChat,
                title: tr('Баталгаажуулах код'),
                caption: tr(
                  '{0} хаяг руу илгээсэн 6 оронтой кодыг оруулна уу.',
                  [widget.email],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ...staggered(base: Motion.stagger * 2, [
                Column(
                  spacing: AppSpacing.md,
                  children: [
                    OtpCodeInput(
                      onChanged: (v) => _code = v,
                      onCompleted: (_) => submit(),
                    ),
                    ResendCodeRow(onResend: widget.onResend),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: AppButton(
                    label: tr('Баталгаажуулах'),
                    loading: state.isLoading,
                    onPressed: submit,
                  ),
                ),
              ]),
            ],
          );
        },
      ),
    );
  }
}
