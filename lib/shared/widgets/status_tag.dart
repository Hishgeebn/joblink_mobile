import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_svg.dart';

/// Small rounded tag with an optional 12px icon ("ai" / "featured").
class StatusTag extends StatelessWidget {
  const StatusTag({
    super.key,
    required this.label,
    required this.color,
    required this.background,
    this.icon,
    this.padding = const EdgeInsets.all(AppSpacing.xs),
    this.medium = false,
    this.radius = AppRadius.sm,
  });

  final String label;
  final Color color;
  final Color background;
  final String? icon;
  final EdgeInsets padding;
  final bool medium;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          if (icon != null) appSvg(icon!, width: 12, height: 12),
          Text(
            label,
            style:
                (medium ? AppTextStyles.caption2Medium : AppTextStyles.caption2)
                    .copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
