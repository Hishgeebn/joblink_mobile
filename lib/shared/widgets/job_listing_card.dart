import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'company_logo.dart';
import 'status_tag.dart';
import '../../core/theme/app_svg.dart';
import '../../core/l10n/tr.dart';

/// White card: logo, title and company; two meta items and a bold line; a
/// divider; a tag with a time; and a full-width button ("Job Listing Card").
class JobListingCard extends StatelessWidget {
  const JobListingCard({
    super.key,
    required this.title,
    required this.company,
    this.logo,
    this.meta = const [],
    this.highlight = '',
    this.tag,
    this.time = '',
    required this.buttonLabel,
    required this.onPressed,
    this.outlinedButton = false,
    this.trailing,
    this.featured = false,
  });

  final String title;
  final String company;
  final String? logo;

  /// (12px icon, text) pairs: place, work type, date...
  final List<(String, String)> meta;
  final String highlight;
  final Widget? tag;
  final String time;
  final String buttonLabel;
  final VoidCallback onPressed;
  final bool outlinedButton;

  /// Beside the title, e.g. the bookmark.
  final Widget? trailing;

  /// Shows the "Онцлох ажлын байр" badge above the title.
  final bool featured;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 19,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          if (featured)
            const Align(alignment: Alignment.centerLeft, child: FeaturedTag()),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              CompanyLogo(name: company, url: logo),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.caption1Medium),
                    Text(company, style: AppTextStyles.caption2),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              if (meta.isNotEmpty) JobMeta(meta),
              if (highlight.isNotEmpty)
                Text(highlight, style: AppTextStyles.caption1Bold),
              Divider(height: 1, color: AppColors.borderPrimary),
            ],
          ),
          Row(
            children: [
              ?tag,
              const Spacer(),
              Text(time, style: AppTextStyles.caption2),
            ],
          ),
          SizedBox(
            height: 40,
            child: Material(
              color: outlinedButton ? Colors.transparent : AppColors.btnPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  outlinedButton ? AppRadius.md : AppRadius.sm,
                ),
                side: outlinedButton
                    ? BorderSide(color: AppColors.strokePrimary)
                    : BorderSide.none,
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                child: Center(
                  child: Text(
                    buttonLabel,
                    style: outlinedButton
                        ? AppTextStyles.body2.copyWith(
                            color: AppColors.strokePrimary,
                            height: 1.2,
                            letterSpacing: -0.07,
                          )
                        : AppTextStyles.body2Bold.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Онцлох ажлын байр": the badge of a job a platform admin featured.
class FeaturedTag extends StatelessWidget {
  const FeaturedTag({super.key});

  @override
  Widget build(BuildContext context) => StatusTag(
    label: tr('Онцлох ажлын байр'),
    icon: AppAssets.sparkleBrandSm,
    color: AppColors.textBrandHover,
    background: AppColors.bgBrandSecondary,
  );
}

/// A row of (12px icon, text) facts: place, work type, date. Empty texts are
/// left out.
class JobMeta extends StatelessWidget {
  const JobMeta(this.items, {super.key});

  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final (icon, text) in items)
          if (text.isNotEmpty)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.xs,
              children: [
                appSvg(icon, width: 12, height: 12),
                Text(
                  text,
                  style: AppTextStyles.caption2.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
      ],
    );
  }
}

/// Small header card with a bold number and a caption ("2 урилга").
class CountCard extends StatelessWidget {
  const CountCard({super.key, required this.value, required this.caption});

  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: AppTextStyles.body2Bold),
          Text(caption, style: AppTextStyles.caption2),
        ],
      ),
    );
  }
}

/// Grey bold section title ("ӨНӨӨДӨР", "Илгээлтийн түүх").
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.body1Bold.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Centered message for empty lists and load errors, with an optional retry.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.xxxl,
        horizontal: AppSpacing.xl,
      ),
      child: Column(
        spacing: AppSpacing.md,
        children: [
          Text(
            message,
            style: AppTextStyles.body2,
            textAlign: TextAlign.center,
          ),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: Text(tr('Дахин оролдох'))),
        ],
      ),
    );
  }
}

/// The arrow every list card ends with.
Widget cardArrow() => appSvg(AppAssets.arrowRight, width: 24, height: 24);
