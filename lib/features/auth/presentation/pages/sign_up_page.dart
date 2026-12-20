import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../domain/auth_user.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_form_cubits.dart';
import '../widgets/auth_alternatives.dart';
import '../widgets/auth_sheet_scaffold.dart';
import '../../../../core/l10n/tr.dart';

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignUpCubit(getIt()),
      child: const _SignUpForm(),
    );
  }
}

class _SignUpForm extends StatefulWidget {
  const _SignUpForm();

  @override
  State<_SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<_SignUpForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    for (final c in [_email, _firstName, _lastName, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  /// The API turns down passwords under 8 characters; say so before asking.
  static String? _newPassword(String? value) {
    final empty = Validators.password(value);
    if (empty != null) return empty;
    return PasswordRules.longEnough(value!)
        ? null
        : tr('Нууц үг хэт богино байна (хамгийн багадаа 8 тэмдэгт).');
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<SignUpCubit>().submit(
      email: _email.text,
      password: _password.text,
      firstName: _firstName.text,
      lastName: _lastName.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SignUpCubit, SubmitState<AuthUser>>(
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
            title: tr('Бүртгүүлэх'),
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.lg,
                children: [
                  Expanded(
                    child: AppTextField(
                      label: tr('Нэр'),
                      hint: tr('Нэр'),
                      controller: _firstName,
                      autofillHints: const [AutofillHints.givenName],
                      textInputAction: TextInputAction.next,
                      validator: Validators.required(tr('Нэрээ оруулна уу.')),
                    ),
                  ),
                  Expanded(
                    child: AppTextField(
                      label: tr('Овог'),
                      hint: tr('Овог'),
                      controller: _lastName,
                      autofillHints: const [AutofillHints.familyName],
                      textInputAction: TextInputAction.next,
                      validator: Validators.required(tr('Овгоо оруулна уу.')),
                    ),
                  ),
                ],
              ),
              AppTextField(
                label: 'Password',
                hint: '********',
                password: true,
                controller: _password,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.done,
                validator: _newPassword,
                onSubmitted: (_) => _submit(),
              ),
              AppButton(
                label: tr('Бүртгүүлэх'),
                loading: state.isLoading,
                onPressed: _submit,
              ),
              AuthAlternatives(
                question: tr('Бүртгэлтэй юу?'),
                action: tr('Нэвтрэх'),
                onAction: () => context.go(Routes.signIn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
