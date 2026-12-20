import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../domain/auth_user.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_form_cubits.dart';
import '../widgets/auth_alternatives.dart';
import '../widgets/auth_sheet_scaffold.dart';
import '../widgets/forgot_password_sheet.dart';
import '../../../../core/l10n/tr.dart';

class SignInPage extends StatelessWidget {
  const SignInPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignInCubit(getIt()),
      child: const _SignInForm(),
    );
  }
}

class _SignInForm extends StatefulWidget {
  const _SignInForm();

  @override
  State<_SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<_SignInForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<SignInCubit>().submit(
      email: _email.text,
      password: _password.text,
    );
  }

  Future<void> _forgotPassword() async {
    final email = await showForgotPasswordSheet(context);
    if (email != null && mounted) context.push(Routes.verifyCode, extra: email);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SignInCubit, SubmitState<AuthUser>>(
      listener: (context, state) {
        if (state.status == SubmitStatus.success) {
          context.read<AuthCubit>().signedIn(state.data!);
        }
        if (state.status == SubmitStatus.failure) {
          context.showMessage(state.error!);
        }
      },
      builder: (context, state) => Form(
        key: _formKey,
        child: AutofillGroup(
          child: AuthSheetScaffold(
            title: tr('Нэвтрэх'),
            children: [
              AppTextField(
                label: 'E-Mail',
                hint: 'gggg@gmail.com',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                validator: Validators.email,
              ),
              AppTextField(
                label: 'Password',
                hint: '********',
                password: true,
                controller: _password,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                validator: Validators.password,
                onSubmitted: (_) => _submit(),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: _forgotPassword,
                  child: Text(
                    'Forgot Your Password?',
                    style: AppTextStyles.caption1Medium.copyWith(
                      color: AppColors.textBrand,
                    ),
                  ),
                ),
              ),
              AppButton(
                label: tr('Нэвтрэх'),
                loading: state.isLoading,
                onPressed: _submit,
              ),
              AuthAlternatives(
                question: tr('Бүртгэлгүй байна уу? '),
                action: tr('Бүртгүүлэх'),
                onAction: () => context.go(Routes.signUp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
