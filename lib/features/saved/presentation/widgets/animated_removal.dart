import 'package:material_ui/material_ui.dart';

import '../../../../shared/motion/motion.dart';

/// Folds [child] away (fades out while its height closes) once [removing]
/// turns true, then calls [onRemoved] so the owner can drop it for real.
class AnimatedRemoval extends StatelessWidget {
  const AnimatedRemoval({
    super.key,
    required this.removing,
    required this.onRemoved,
    required this.child,
  });

  final bool removing;
  final VoidCallback onRemoved;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: removing ? 0 : 1),
      duration: Motion.reduced(context) ? Duration.zero : Motion.medium,
      curve: Motion.exit,
      onEnd: removing ? onRemoved : null,
      child: child,
      builder: (_, t, child) => ClipRect(
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: t,
          child: Opacity(
            opacity: t,
            child: Transform.scale(scale: 0.96 + 0.04 * t, child: child),
          ),
        ),
      ),
    );
  }
}
