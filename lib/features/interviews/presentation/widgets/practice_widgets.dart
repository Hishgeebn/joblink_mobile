import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/motion/motion.dart';
import '../../domain/practice.dart';
import '../../../../core/l10n/tr.dart';

/// The coach's avatar with three bouncing dots, while the AI thinks.
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key, this.caption});

  /// e.g. "Хариултыг үнэлж байна…"; shown under the dots.
  final String? caption;

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget dot(int i) => AnimatedBuilder(
      animation: _controller,
      builder: (_, child) {
        // Each dot rises in turn: a sine bump shifted by a third.
        final t = (_controller.value - i / 3) % 1;
        final lift = t < 0.5 ? (t * 2) : (2 - t * 2);
        return Transform.translate(
          offset: Offset(0, -4 * Curves.easeInOut.transform(lift)),
          child: child,
        );
      },
      child: Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: AppColors.textTertiary,
          shape: BoxShape.circle,
        ),
      ),
    );
    return FadeSlideIn(
      offset: const Offset(-16, 4),
      child: Semantics(
        label: tr('AI бодож байна'),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.sm,
          children: [
            const CoachAvatar(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.lg,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgBrandBubble,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 5,
                    children: [dot(0), dot(1), dot(2)],
                  ),
                ),
                if (widget.caption case final caption?)
                  Text(
                    caption,
                    style: AppTextStyles.caption2.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The sparkle avatar of the AI messages (same as the CV chat's).
class CoachAvatar extends StatelessWidget {
  const CoachAvatar({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppColors.bgBrandSecondary,
      borderRadius: BorderRadius.circular(AppRadius.sm),
    ),
    child: appSvg(AppAssets.sparkle, width: 24, height: 24),
  );
}

/// The coach's note on one answer, under the answer bubble. General advice
/// (AI unavailable) gets a muted look so it isn't mistaken for a review.
class AnswerFeedback extends StatelessWidget {
  const AnswerFeedback({super.key, required this.turn, this.inset = true});

  final PracticeTurn turn;

  /// Lined up under the chat bubbles' text; off outside the chat.
  final bool inset;

  @override
  Widget build(BuildContext context) {
    return FadeSlideIn(
      delay: const Duration(milliseconds: 120),
      child: Padding(
        padding: inset
            ? const EdgeInsets.only(left: 44, right: 20)
            : EdgeInsets.zero,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: turn.aiFeedback
                ? AppColors.bgBrandSecondary
                : AppColors.bgSecondary,
            border: Border.all(color: AppColors.strokeSecondary),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Row(
                spacing: AppSpacing.xs,
                children: [
                  appSvg(AppAssets.sparkleBrandSm, width: 16, height: 16),
                  Text(
                    turn.aiFeedback ? tr('AI санал') : tr('Ерөнхий зөвлөмж'),
                    style: AppTextStyles.caption2Bold.copyWith(
                      color: AppColors.textBrandStrong,
                    ),
                  ),
                ],
              ),
              Text(
                turn.feedback,
                style: AppTextStyles.caption2.copyWith(
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A past practice on the prep page: kind, date, and the score or progress.
class PracticeHistoryTile extends StatelessWidget {
  const PracticeHistoryTile({
    super.key,
    required this.session,
    required this.onTap,
  });

  final PracticeSession session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = session;
    final status = !s.finished
        ? tr('Үргэлжлүүлэх · {0}/{1}', [s.answeredCount, s.questionCount])
        : s.score != null
        ? '${s.score}/100'
        : tr('Дууссан');
    return Pressable(
      child: Material(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.borderPrimary),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.xs,
                    children: [
                      Text(
                        s.kind.title,
                        style: AppTextStyles.caption1Bold.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                      Text(
                        [
                          if (s.jobTitle.isNotEmpty) s.jobTitle,
                          if (s.startedAt case final at?) Fmt.date(at),
                        ].join(' · '),
                        style: AppTextStyles.caption2.copyWith(
                          color: AppColors.textTertiary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Text(
                  status,
                  style: AppTextStyles.caption1Bold.copyWith(
                    color: s.finished && s.score != null
                        ? AppColors.textBrandHover
                        : AppColors.textTertiary,
                  ),
                ),
                appSvg(AppAssets.arrowRightGrey, width: 16, height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
