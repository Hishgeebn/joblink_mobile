import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/theme/app_text_styles.dart';

/// A white card of rows ("contact"), optionally titled.
class SettingsCard extends StatelessWidget {
  const SettingsCard({
    super.key,
    required this.children,
    this.title,
    this.gap = AppSpacing.lg,
  });

  final String? title;
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.lgWide,
        children: [
          if (title != null) Text(title!, style: AppTextStyles.body2Bold),
          Column(spacing: gap, children: children),
        ],
      ),
    );
  }
}

/// Icon, label and a chevron; tappable.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final String icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          appSvg(icon, width: 24, height: 24),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.caption2Medium.copyWith(
                color: danger ? AppColors.errorSoft : AppColors.textPrimary,
              ),
            ),
          ),
          appSvg(AppAssets.chevronRight, width: 24, height: 24),
        ],
      ),
    );
  }
}

/// Icon, bold title, caption and a trailing mark (what export/delete covers).
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.icon,
    required this.title,
    required this.caption,
    this.trailing,
  });

  final String icon;
  final String title;
  final String caption;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.sm,
      children: [
        appSvg(icon, width: 24, height: 24),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.caption1Bold.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(caption, style: AppTextStyles.caption2),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Grey bold group heading ("ЕРӨНХИЙ ТОХИРГОО").
class GroupTitle extends StatelessWidget {
  const GroupTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppTextStyles.body2Bold.copyWith(color: AppColors.textTertiary),
  );
}

/// The big rounded icon, title and caption heading a screen.
class ScreenHeading extends StatelessWidget {
  const ScreenHeading({
    super.key,
    required this.icon,
    required this.title,
    required this.caption,
    this.danger = false,
  });

  final String icon;
  final String title;
  final String caption;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.md,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: danger
                ? AppColors.bgErrorPrimary
                : AppColors.bgBrandSecondary,
            borderRadius: BorderRadius.circular(AppRadius.xxl),
          ),
          child: appSvg(icon, width: 32, height: 32),
        ),
        Text(title, style: AppTextStyles.h6, textAlign: TextAlign.center),
        Text(
          caption,
          style: AppTextStyles.caption1.copyWith(color: AppColors.textTertiary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// A circle radio drawn like the design's ("Ratio Components").
class RadioDot extends StatelessWidget {
  const RadioDot({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => selected
      ? appSvg(AppAssets.radioChecked, width: 20, height: 20)
      : Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: AppColors.bgPrimary,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.borderPrimary, width: 1.5),
          ),
        );
}
