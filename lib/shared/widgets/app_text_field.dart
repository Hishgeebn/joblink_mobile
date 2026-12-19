import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_svg.dart';

enum AppTextFieldVariant {
  /// Bottom border only, 48 high (sign in / sign up).
  underline,

  /// Rounded box, 40 high (sheets and cards).
  outlined,
}

/// Label above an input ("Textfield" in Figma). With [password] the text is
/// hidden behind an eye toggle.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.variant = AppTextFieldVariant.underline,
    this.password = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.labelStyle,
    this.hintStyle,
    this.fillColor,
    this.bordered = true,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final AppTextFieldVariant variant;
  final bool password;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextStyle? labelStyle;
  final TextStyle? hintStyle;
  final Color? fillColor;

  /// Outlined only: false draws no border at rest (a plain filled box, as on
  /// the personal-info form); focus and error borders still show.
  final bool bordered;

  /// More than one line for longer text (a comment); [maxLength] adds a
  /// counter under the field.
  final int? minLines;
  final int? maxLines;
  final int? maxLength;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscured = widget.password;

  bool get _underline => widget.variant == AppTextFieldVariant.underline;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Text(
          widget.label,
          style: widget.labelStyle ?? AppTextStyles.body2Medium,
        ),
        TextFormField(
          controller: widget.controller,
          obscureText: _obscured,
          minLines: widget.minLines,
          maxLines: widget.password ? 1 : widget.maxLines,
          maxLength: widget.maxLength,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          validator: widget.validator,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          style: _underline
              ? AppTextStyles.body2Medium
              : AppTextStyles.body2.copyWith(color: AppColors.textPrimary),
          cursorColor: AppColors.actionPrimary,
          decoration: _underline
              ? _underlineDecoration()
              : _outlinedDecoration(),
        ),
      ],
    );
  }

  InputDecoration _underlineDecoration() {
    UnderlineInputBorder border(Color color) =>
        UnderlineInputBorder(borderSide: BorderSide(color: color));
    return InputDecoration(
      hintText: widget.hint,
      hintStyle:
          widget.hintStyle ??
          AppTextStyles.body2Medium.copyWith(
            color: AppColors.textSecondary.withValues(alpha: 0.5),
          ),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 14,
      ),
      border: border(AppColors.borderPrimary),
      enabledBorder: border(AppColors.borderPrimary),
      focusedBorder: border(AppColors.actionPrimary),
      errorBorder: border(AppColors.error),
      focusedErrorBorder: border(AppColors.error),
      errorStyle: AppTextStyles.caption1.copyWith(color: AppColors.error),
      suffixIcon: _eyeToggle(size: 20, asset: AppAssets.eyeCross),
      suffixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 20),
    );
  }

  InputDecoration _outlinedDecoration() {
    final rest = widget.bordered ? AppColors.borderPrimary : Colors.transparent;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: BorderSide(color: color),
    );
    return InputDecoration(
      hintText: widget.hint,
      hintStyle:
          widget.hintStyle ??
          AppTextStyles.body2.copyWith(color: AppColors.textTertiary),
      isDense: true,
      filled: true,
      fillColor: widget.fillColor ?? AppColors.bgPrimary,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 10,
      ),
      border: border(rest),
      enabledBorder: border(rest),
      focusedBorder: border(AppColors.actionPrimary),
      errorBorder: border(AppColors.error),
      focusedErrorBorder: border(AppColors.error),
      errorStyle: AppTextStyles.caption1.copyWith(color: AppColors.error),
      suffixIcon: _eyeToggle(size: 18, asset: AppAssets.eyeCrossDark),
      suffixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 18),
    );
  }

  Widget? _eyeToggle({required double size, required String asset}) {
    if (!widget.password) return null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _obscured = !_obscured),
      child: Center(
        widthFactor: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: _obscured
              ? appSvg(asset, width: size, height: size)
              : Icon(
                  Icons.visibility_outlined,
                  size: size,
                  color: AppColors.fgQuaternary,
                ),
        ),
      ),
    );
  }
}
