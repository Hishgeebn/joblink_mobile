import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// A row of tab pills ("Tab"): the selected one dark brand, the rest light.
class TabChips extends StatelessWidget {
  const TabChips({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: AppSpacing.md,
        children: [
          for (var i = 0; i < labels.length; i++)
            Material(
              color: i == selected
                  ? AppColors.bgBrandSolidHover
                  : AppColors.bgBrandPrimary,
              borderRadius: BorderRadius.circular(AppRadius.md),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onChanged(i),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    labels[i],
                    style: AppTextStyles.caption1.copyWith(
                      color: i == selected
                          ? Colors.white
                          : AppColors.textSecondary,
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
