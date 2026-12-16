import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// The company's logo in a rounded white square, or its first letter.
class CompanyLogo extends StatelessWidget {
  const CompanyLogo({super.key, required this.name, this.url, this.size = 32});

  final String name;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final letter = Center(
      child: Text(
        name.isEmpty ? '?' : name[0].toUpperCase(),
        style: AppTextStyles.caption1Bold.copyWith(
          color: AppColors.textBrandHover,
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        width: size,
        height: size,
        color: url == null ? AppColors.bgBrandSecondary : Colors.white,
        child: url == null
            ? letter
            : CachedNetworkImage(
                imageUrl: url!,
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => ColoredBox(
                  color: AppColors.bgBrandSecondary,
                  child: letter,
                ),
              ),
      ),
    );
  }
}
