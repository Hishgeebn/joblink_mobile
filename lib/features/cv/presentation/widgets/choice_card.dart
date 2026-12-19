import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../shared/motion/motion.dart';

/// Icon above a label in a light card ("Stat Card / Mobile"); one answer.
/// Without an icon it is a skill card. [selected] gives it a brand outline.
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final String? icon;
  final String label;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      enabled: onTap != null,
      child: AnimatedContainer(
        duration: Motion.fast,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.bgBrandSecondary
              : AppColors.bgBrandPrimary,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? AppColors.strokePrimary : AppColors.borderPrimary,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(AppRadius.md),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
                children: [
                  if (icon != null)
                    SizedBox(
                      height: 40,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: appSvg(icon!, width: 24, height: 24),
                      ),
                    ),
                  Text(label, style: AppTextStyles.body1Medium),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// [ChoiceCard]s two per row, rising in one row after another.
class ChoiceGrid extends StatelessWidget {
  const ChoiceGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 17,
      children: [
        for (var i = 0; i < children.length; i += 2)
          FadeSlideIn.staggered(
            index: i ~/ 2,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sm,
                children: [
                  Expanded(child: children[i]),
                  Expanded(
                    child: i + 1 < children.length
                        ? children[i + 1]
                        : const SizedBox(),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
