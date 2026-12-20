import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/feedback_card.dart';
import '../../../../core/l10n/tr.dart';

/// The "success" card as a dialog, springing in with a light haptic tick so
/// the moment feels finished. Dismissed only with its button ("Дуусгах").
Future<void> showSuccessDialog(
  BuildContext context, {
  required String title,
  required String caption,
  String? buttonLabel,
}) {
  HapticFeedback.lightImpact();
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: _SpringIn(
        child: FeedbackCard(
          title: title,
          caption: caption,
          buttonLabel: buttonLabel ?? tr('Дуусгах'),
          onPressed: () => Navigator.of(dialogContext).pop(),
        ),
      ),
    ),
  );
}

/// Grows [child] from a little smaller with a slight overshoot, once.
class _SpringIn extends StatelessWidget {
  const _SpringIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.82, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Motion.emphasized,
      child: child,
      builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
    );
  }
}
