import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/motion/motion.dart';
import '../../domain/onboarding_item.dart';
import '../../../../core/l10n/tr.dart';

/// Illustration, title and description of one onboarding page ("Feature Card").
///
/// While [active] turns on, the illustration settles from a slight zoom and
/// the text rises in, so each page arrives as it becomes the current one.
class OnboardingSlide extends StatelessWidget {
  const OnboardingSlide({super.key, required this.item, this.active = true});

  final OnboardingItem item;
  final bool active;

  static const _imageMaxHeight = 398.0;

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reduced(context);
    final shown = active || reduced;
    Duration time(Duration d) => reduced ? Duration.zero : d;

    return Column(
      children: [
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: _imageMaxHeight),
            child: AnimatedScale(
              scale: shown ? 1 : 0.94,
              duration: time(const Duration(milliseconds: 420)),
              curve: Motion.enter,
              child: _Illustration(image: item.image),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Column(
          spacing: AppSpacing.sm,
          children: [
            _Rise(
              shown: shown,
              duration: time(Motion.slow),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Text(
                  tr(item.title),
                  style: AppTextStyles.h6,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            // A beat after the title.
            _Rise(
              shown: shown,
              duration: time(Motion.slow + Motion.stagger * 2),
              child: Text(
                tr(item.description),
                style: AppTextStyles.body2,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Fades and lifts [child] in while [shown]; drops it back out otherwise.
class _Rise extends StatelessWidget {
  const _Rise({
    required this.shown,
    required this.duration,
    required this.child,
  });

  final bool shown;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: shown ? 1 : 0,
      duration: duration,
      curve: Motion.enter,
      child: AnimatedSlide(
        offset: shown ? Offset.zero : const Offset(0, 0.4),
        duration: duration,
        curve: Motion.enter,
        child: child,
      ),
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
      return ColoredBox(color: AppColors.bgPrimary, child: SizedBox.expand());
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
