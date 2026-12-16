import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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

/// "Таны CV бэлэн боллоо": profile score, matching jobs, and the way to them.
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
                SubmitState<({CvData data, int jobs})>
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
                        Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Text(
                                'АМЖИЛТТАЙ',
                                style: AppTextStyles.caption2Medium.copyWith(
                                  color: AppColors.textBrand,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Text(
                                'Таны CV бэлэн боллоо',
                                style: AppTextStyles.h5.copyWith(
                                  color: AppColors.textBrandHover,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Text(
                                'CV-гээ одоо тохирох ажлын байруудад илгээх боломжтой.',
                                style: AppTextStyles.caption2Medium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                        _Stats(score: ready?.data.score, jobs: ready?.jobs),
                        CvTipCard(
                          icon: AppAssets.cvDocument,
                          iconBackground: AppColors.bgBrandSecondary,
                          background: AppColors.btnPrimary,
                          title: 'Таарсан ажлууд руу CV илгээх',
                          titleStyle: AppTextStyles.caption1Bold,
                          caption: ready == null
                              ? '...'
                              : 'Танд тохирох ${ready.jobs} ажлын байр',
                          captionStyle: AppTextStyles.caption2.copyWith(
                            color: AppColors.textSecondaryHover,
                          ),
                          trailing: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: SvgPicture.asset(
                              AppAssets.arrowRightDark,
                              width: 24,
                              height: 24,
                            ),
                          ),
                          onTap: () => context.push(Routes.recommendedJobs),
                        ),
                        Center(
                          child: TextButton(
                            onPressed: () => context.go(Routes.home),
                            child: Text(
                              'Буцах',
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
              child: SvgPicture.asset(
                AppAssets.starsSmall,
                width: 12,
                height: 12,
              ),
            ),
          ),
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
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
            child: SvgPicture.asset(
              AppAssets.checkWhite,
              width: 24,
              height: 24,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 128),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SvgPicture.asset(
                AppAssets.plusSmall,
                width: 12,
                height: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({this.score, this.jobs});

  final int? score;
  final int? jobs;

  @override
  Widget build(BuildContext context) {
    Widget stat(String value, String label) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.h6.copyWith(color: AppColors.textBrand),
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
      decoration: const BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(color: AppColors.borderPrimary),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            stat(score == null ? '–' : '$score%', 'Профайлын оноо'),
            const VerticalDivider(width: 1, color: AppColors.borderPrimary),
            stat(jobs == null ? '–' : '$jobs', 'Тохирох ажил'),
          ],
        ),
      ),
    );
  }
}
