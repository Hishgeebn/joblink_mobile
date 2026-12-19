import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../motion/motion.dart';

/// A row of tab pills ("Tab"): the selected one dark brand, the rest light.
class TabChips extends StatelessWidget {
  const TabChips({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.inactiveColor,
    this.inactiveTextColor,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  /// Defaults to the light brand fill; the saved screen uses white.
  final Color? inactiveColor;

  /// Defaults to secondary text.
  final Color? inactiveTextColor;

  @override
  Widget build(BuildContext context) {
    final duration = Motion.reduced(context) ? Duration.zero : Motion.medium;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: AppSpacing.md,
        children: [
          for (var i = 0; i < labels.length; i++)
            Pressable(
              child: AnimatedContainer(
                duration: duration,
                curve: Motion.enter,
                decoration: BoxDecoration(
                  color: i == selected
                      ? AppColors.bgBrandSolidHover
                      : inactiveColor ?? AppColors.bgBrandPrimary,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                clipBehavior: Clip.antiAlias,
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: () => onChanged(i),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: AnimatedDefaultTextStyle(
                        duration: duration,
                        style: AppTextStyles.caption1.copyWith(
                          color: i == selected
                              ? Colors.white
                              : inactiveTextColor ?? AppColors.textSecondary,
                        ),
                        child: Text(labels[i]),
                      ),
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
