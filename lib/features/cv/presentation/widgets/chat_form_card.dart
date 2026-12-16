import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// White card holding a few fields and a "Үргэлжлүүлэх →" button, shown under
/// a chat question.
class ChatFormCard extends StatefulWidget {
  const ChatFormCard({
    super.key,
    required this.fields,
    required this.onSubmit,
    this.loading = false,
  });

  final List<Widget> fields;

  /// Called after the fields validate.
  final VoidCallback onSubmit;
  final bool loading;

  @override
  State<ChatFormCard> createState() => _ChatFormCardState();
}

class _ChatFormCardState extends State<ChatFormCard> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        border: Border.all(color: AppColors.borderPrimary),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            for (final field in widget.fields)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: field,
              ),
            Material(
              color: AppColors.btnPrimary,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: widget.loading
                    ? null
                    : () {
                        if (_formKey.currentState!.validate()) {
                          widget.onSubmit();
                        }
                      },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: AppSpacing.xs,
                    children: [
                      Text(
                        'Үргэлжлүүлэх',
                        style: AppTextStyles.caption1.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      widget.loading
                          ? const SizedBox.square(
                              dimension: 24,
                              child: Padding(
                                padding: EdgeInsets.all(4),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                            )
                          : SvgPicture.asset(
                              AppAssets.arrowRightWhite,
                              width: 24,
                              height: 24,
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

/// Label above an underlined input, sized like the chat form's fields
/// (16/24 placeholder).
class ChatField extends StatelessWidget {
  const ChatField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.validator,
    this.keyboardType,
    this.readOnly = false,
    this.onTap,
    this.autofillHints,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final bool readOnly;
  final VoidCallback? onTap;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    UnderlineInputBorder border(Color c) =>
        UnderlineInputBorder(borderSide: BorderSide(color: c));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Text(label, style: AppTextStyles.body2Medium),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          readOnly: readOnly,
          onTap: onTap,
          autofillHints: autofillHints,
          style: AppTextStyles.body1Medium.copyWith(
            color: readOnly && onTap == null
                ? AppColors.textTertiary
                : AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.body1Medium.copyWith(
              color: AppColors.textTertiary,
            ),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 12,
            ),
            border: border(AppColors.borderPrimary),
            enabledBorder: border(AppColors.borderPrimary),
            focusedBorder: border(AppColors.actionPrimary),
            errorBorder: border(AppColors.error),
            focusedErrorBorder: border(AppColors.error),
            errorStyle: AppTextStyles.caption1.copyWith(color: AppColors.error),
          ),
        ),
      ],
    );
  }
}
