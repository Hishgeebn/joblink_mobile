import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_svg.dart';
import '../motion/motion.dart';

/// A circle radio drawn like the design's ("Ratio Components").
class RadioDot extends StatelessWidget {
  const RadioDot({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: Motion.reduced(context) ? Duration.zero : Motion.medium,
    switchInCurve: Motion.emphasized,
    switchOutCurve: Motion.exit,
    transitionBuilder: (child, animation) =>
        ScaleTransition(scale: animation, child: child),
    child: selected
        ? appSvg(AppAssets.radioChecked, width: 20, height: 20)
        : Container(
            key: const ValueKey(false),
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.bgPrimary,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderPrimary, width: 1.5),
            ),
          ),
  );
}
