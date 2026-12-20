import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import 'password_requirements.dart';
import '../../../../core/l10n/tr.dart';

/// "Нууц үгээ шинэчлэх" card ("Settings Card" in Figma). The current-password
/// field is for a signed-in change; a reset by code leaves it out.
class ChangePasswordCard extends StatefulWidget {
  const ChangePasswordCard({
    super.key,
    required this.onSubmit,
    this.askCurrent = false,
    this.loading = false,
    this.buttonLabel,
  });

  final bool askCurrent;
  final bool loading;

  /// Defaults to "Нууц Үг Шинэчлэх".
  final String? buttonLabel;

  /// Called with (current password or null, new password).
  final void Function(String? current, String newPassword) onSubmit;

  @override
  State<ChangePasswordCard> createState() => _ChangePasswordCardState();
}

class _ChangePasswordCardState extends State<ChangePasswordCard> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _repeat = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _repeat.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmit(widget.askCurrent ? _current.text : null, _new.text);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lgWide,
          children: [
            Text(tr('Нууц үгээ шинэчлэх'), style: AppTextStyles.body1Bold),
            Column(
              spacing: AppSpacing.lg,
              children: [
                if (widget.askCurrent)
                  AppTextField(
                    label: tr('Одоогийн нууц үг'),
                    hint: tr('Одоогийн нууц үгээ оруулна уу'),
                    variant: AppTextFieldVariant.outlined,
                    password: true,
                    controller: _current,
                    autofillHints: const [AutofillHints.password],
                    textInputAction: TextInputAction.next,
                    validator: Validators.password,
                  ),
                AppTextField(
                  label: tr('Шинэ нууц үг'),
                  hint: tr('Шинэ нууц үгээ оруулна уу'),
                  variant: AppTextFieldVariant.outlined,
                  password: true,
                  controller: _new,
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() {}),
                  validator: (v) => PasswordRules.all(v ?? '')
                      ? null
                      : tr('Нууц үг доорх шаардлагыг хангах ёстой.'),
                ),
                AppTextField(
                  label: tr('Шинэ нууц үг давтах'),
                  hint: tr('Шинэ нууц үгээ дахин оруулна уу'),
                  variant: AppTextFieldVariant.outlined,
                  password: true,
                  controller: _repeat,
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  validator: (v) =>
                      v == _new.text ? null : tr('Нууц үг таарахгүй байна.'),
                ),
              ],
            ),
            PasswordRequirements(password: _new.text),
            AppButton(
              label: widget.buttonLabel ?? tr('Нууц Үг Шинэчлэх'),
              loading: widget.loading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
