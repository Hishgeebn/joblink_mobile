import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/onboarding_item.dart';

/// Illustration, title and description of one onboarding page ("Feature Card").
class OnboardingSlide extends StatelessWidget {
  const OnboardingSlide({super.key, required this.item});

  final OnboardingItem item;

  static const _imageMaxHeight = 398.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: _imageMaxHeight),
            child: _Illustration(image: item.image),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Column(
          spacing: AppSpacing.sm,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Text(
                item.title,
                style: AppTextStyles.h6,
                textAlign: TextAlign.center,
              ),
            ),
            Text(
              item.description,
              style: AppTextStyles.body2,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ],
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration({this.image});

  final String? image;

  @override
  Widget build(BuildContext context) {
    final image = this.image;
    if (image == null) {
      return const ColoredBox(
        color: AppColors.bgPrimary,
        child: SizedBox.expand(),
      );
    }
    return ColoredBox(
      color: AppColors.bgSecondary,
      child: ClipRect(
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Image.asset(
            image,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
      ),
    );
  }
}
