import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/motion/motion.dart';

import '../../../../app/routes.dart';
import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../domain/cv_data.dart';
import '../cubit/cv_cubits.dart';
import '../widgets/cv_cards.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/l10n/tr.dart';

/// "Таны CV бэлэн боллоо": the AI's CV score (else the profile score), matching jobs, and the way to them.
class CvReadyPage extends StatelessWidget {
  const CvReadyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CvReadyCubit(getIt(), getIt())..load(),
      child: Scaffold(
        body: SafeArea(
          child:
              BlocConsumer<
                CvReadyCubit,
                SubmitState<({CvData data, int jobs, int? aiScore})>
              >(
                listener: (context, state) {
                  if (state.status == SubmitStatus.failure) {
                    context.showMessage(state.error!);
                  }
                },
                builder: (context, state) {
                  final ready = state.data;
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.lgWide,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.md,
                      children: [
                        const _SuccessBadge(),
                        FadeSlideIn.staggered(
                          index: 2,
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Text(
                                  tr('АМЖИЛТТАЙ'),
                                  style: AppTextStyles.caption2Medium.copyWith(
                                    color: AppColors.textBrand,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Text(
                                  tr('Таны CV бэлэн боллоо'),
                                  style: AppTextStyles.h5.copyWith(
                                    color: AppColors.textBrandHover,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Text(
                                  tr(
                                    'CV-гээ одоо тохирох ажлын байруудад илгээх боломжтой.',
                                  ),
                                  style: AppTextStyles.caption2Medium.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                        FadeSlideIn.staggered(
                          index: 3,
                          child: _Stats(
                            score: ready?.aiScore ?? ready?.data.score,
                            ai: ready?.aiScore != null,
                            jobs: ready?.jobs,
                          ),
                        ),
                        FadeSlideIn.staggered(
                          index: 4,
                          child: CvTipCard(
                            icon: AppAssets.cvDocument,
                            iconBackground: AppColors.bgBrandSecondary,
                            background: AppColors.btnPrimary,
                            title: tr('Таарсан ажлууд руу CV илгээх'),
                            titleStyle: AppTextStyles.caption1Bold,
                            caption: ready == null
                                ? '...'
                                : tr('Танд тохирох {0} ажлын байр', [
                                    ready.jobs,
                                  ]),
                            captionStyle: AppTextStyles.caption2.copyWith(
                              color: AppColors.textSecondaryHover,
                            ),
                            trailing: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: appSvg(
                                AppAssets.arrowRightDark,
                                width: 24,
                                height: 24,
                              ),
                            ),
                            onTap: () => context.push(Routes.recommendedJobs),
                          ),
                        ),
                        // "✓ CV Илгээх": the same way into the matching jobs.
                        FadeSlideIn.staggered(
                          index: 5,
                          child: Pressable(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  context.push(Routes.recommendedJobs),
                              icon: appSvg(
                                AppAssets.checkBrand,
                                width: 24,
                                height: 24,
                              ),
                              label: Text(tr('CV Илгээх')),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(56),
                                foregroundColor: AppColors.textBrand,
                                textStyle: AppTextStyles.body1,
                                side: BorderSide(
                                  color: AppColors.strokePrimary,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.sm,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Center(
                          child: TextButton(
                            onPressed: () => context.go(Routes.home),
                            child: Text(
                              tr('Буцах'),
                              style: AppTextStyles.caption1Medium.copyWith(
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
        ),
      ),
    );
  }
}

/// The check with its glow and two small sparkles.
class _SuccessBadge extends StatelessWidget {
  const _SuccessBadge();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 148,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: AppSpacing.xs,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 128),
            child: Align(
              alignment: Alignment.centerRight,
              child: appSvg(AppAssets.starsSmall, width: 12, height: 12),
            ),
          ),
          // The check pops in, then the copy rises under it.
          FadeSlideIn(
            offset: Offset.zero,
            scale: 0.5,
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.btnPrimary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.strokeSecondary,
                    offset: Offset(2, 6),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: appSvg(AppAssets.checkWhite, width: 24, height: 24),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 128),
            child: Align(
              alignment: Alignment.centerLeft,
              child: appSvg(AppAssets.plusSmall, width: 12, height: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({this.score, this.ai = false, this.jobs});

  final int? score;

  /// [score] is the AI's CV score, not the profile completeness.
  final bool ai;
  final int? jobs;

  @override
  Widget build(BuildContext context) {
    final valueStyle = AppTextStyles.h6.copyWith(color: AppColors.textBrand);
    Widget stat(num? value, String suffix, String label) => Expanded(
      child: Column(
        children: [
          value == null
              ? Text('–', style: valueStyle)
              : CountUp(
                  value: value,
                  style: valueStyle,
                  format: (n) => '${n.round()}$suffix',
                ),
          Text(
            label,
            style: AppTextStyles.caption2.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(color: AppColors.borderPrimary),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            stat(score, '%', ai ? tr('Нийцлийн оноо') : tr('Профайлын оноо')),
            VerticalDivider(width: 1, color: AppColors.borderPrimary),
            stat(jobs, '', tr('Тохирох ажил')),
          ],
        ),
      ),
    );
  }
}
