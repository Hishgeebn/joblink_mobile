import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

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
      border: border(AppColors.borderPrimary),
      enabledBorder: border(AppColors.borderPrimary),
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
              ? SvgPicture.asset(asset, width: size, height: size)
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
