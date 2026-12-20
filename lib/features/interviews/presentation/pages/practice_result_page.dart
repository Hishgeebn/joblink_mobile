import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../cv/presentation/widgets/cv_cards.dart';
import '../../domain/practice.dart';
import '../cubit/practice_cubit.dart';
import '../widgets/practice_widgets.dart';
import '../../../../core/l10n/tr.dart';

/// The end of a practice interview: the AI's score and summary, what went
/// well, what to work on, and each answer with its note.
class PracticeResultPage extends StatelessWidget {
  const PracticeResultPage({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PracticeResultCubit(getIt(), id)..load(),
      child: const _ResultView(),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBackBar(title: tr('Ярилцлагын дүгнэлт')),
          Expanded(
            child:
                BlocBuilder<PracticeResultCubit, SubmitState<PracticeSession>>(
                  builder: (context, state) => FadeSwitcher(
                    child: switch (state) {
                      SubmitState(data: final session?) => _Result(
                        key: const ValueKey('result'),
                        session: session,
                      ),
                      SubmitState(status: SubmitStatus.failure) => Center(
                        key: const ValueKey('error'),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: AppSpacing.md,
                          children: [
                            Text(state.error!, textAlign: TextAlign.center),
                            TextButton(
                              onPressed: context
                                  .read<PracticeResultCubit>()
                                  .load,
                              child: Text(tr('Дахин оролдох')),
                            ),
                          ],
                        ),
                      ),
                      _ => const Center(
                        key: ValueKey('loading'),
                        child: CircularProgressIndicator(),
                      ),
                    },
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({super.key, required this.session});

  final PracticeSession session;

  @override
  Widget build(BuildContext context) {
    final s = session;
    var block = 0;
    Widget enter(Widget child) =>
        FadeSlideIn.staggered(index: block++, child: child);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        enter(
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.bgBrandSecondary,
              border: Border.all(color: AppColors.strokeSecondary),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [
                Text(
                  s.kind.title.toUpperCase(),
                  style: AppTextStyles.body1Medium.copyWith(
                    color: AppColors.textBrandStrong,
                  ),
                ),
                if (s.score case final score?)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      CountUp(
                        value: score,
                        style: AppTextStyles.display2.copyWith(
                          color: AppColors.textBrandHover,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Text('/100', style: AppTextStyles.body1Medium),
                      ),
                    ],
                  )
                else
                  Text(
                    tr('Оноо гараагүй'),
                    style: AppTextStyles.h6.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                Text(
                  s.summary,
                  style: AppTextStyles.caption1Medium.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
                Text(
                  [
                    tr('{0}/{1} асуултад хариулсан', [
                      s.answeredCount,
                      s.questionCount,
                    ]),
                    if (s.jobTitle.isNotEmpty) s.jobTitle,
                  ].join(' · '),
                  style: AppTextStyles.caption2.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lgWide),
        for (final strength in s.strengths) ...[
          enter(
            CvTipCard(
              icon: AppAssets.checkBrandLg,
              iconBackground: AppColors.bgBrandSecondary,
              title: tr('Давуу тал'),
              caption: strength,
              captionStyle: AppTextStyles.caption2,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        for (final tip in s.improvements) ...[
          enter(
            CvTipCard(
              icon: AppAssets.plusWarning,
              iconBackground: AppColors.bgWarningPrimary,
              title: s.aiResult ? tr('Сайжруулах') : tr('Ерөнхий зөвлөмж'),
              caption: tip,
              captionStyle: AppTextStyles.caption2,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        const SizedBox(height: AppSpacing.sm),
        enter(
          AppButton(
            label: tr('Дахин дадлага хийх'),
            bold: true,
            trailingIcon: AppAssets.arrowRightWhite,
            onPressed: () =>
                context.pushReplacement(Routes.practiceStart(s.kind)),
          ),
        ),
        if (s.turns.any((t) => t.answered)) ...[
          const SizedBox(height: AppSpacing.xl),
          Text(tr('Таны хариултууд'), style: AppTextStyles.body2Bold),
          const SizedBox(height: AppSpacing.md),
          for (final turn in s.turns.where((t) => t.answered)) ...[
            Text(
              '${turn.number}. ${turn.question}',
              style: AppTextStyles.caption1Bold.copyWith(
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              turn.answer,
              style: AppTextStyles.caption2.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
            if (turn.feedback.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              AnswerFeedback(turn: turn, inset: false),
            ],
            const SizedBox(height: AppSpacing.lg),
          ],
        ],
      ],
    );
  }
}
