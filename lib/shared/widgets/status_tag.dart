import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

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
  });

  final String label;
  final Color color;
  final Color background;
  final String? icon;
  final EdgeInsets padding;
  final bool medium;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          if (icon != null) SvgPicture.asset(icon!, width: 12, height: 12),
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
