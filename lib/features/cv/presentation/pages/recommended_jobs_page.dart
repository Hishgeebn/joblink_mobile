import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../domain/cv_data.dart';
import '../cubit/cv_cubits.dart';

/// Jobs the API recommends for the profile, best match first. A stand-in
/// until the job search section ("Ажил хайх") is built.
class RecommendedJobsPage extends StatelessWidget {
  const RecommendedJobsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RecommendedJobsCubit(getIt())..loadMore(),
      child: Scaffold(
        body: Column(
          children: [
            const AppBackBar(title: 'Танд тохирох ажлууд'),
            Expanded(
              child: BlocBuilder<RecommendedJobsCubit, RecommendedJobsState>(
                builder: (context, state) {
                  if (state.jobs.isEmpty && state.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.jobs.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Text(
                          state.error ?? 'Одоогоор тохирох ажил олдсонгүй. Ур чадвараа нэмээд дахин үзээрэй.',
                          style: AppTextStyles.body2,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  return NotificationListener<ScrollNotification>(
                    onNotification: (n) {
                      if (n.metrics.extentAfter < 300) {
                        context.read<RecommendedJobsCubit>().loadMore();
                      }
                      return false;
                    },
                    child: ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      itemCount: state.jobs.length + (state.hasMore ? 1 : 0),
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, i) => i == state.jobs.length
                          ? const Center(child: CircularProgressIndicator())
                          : _JobCard(job: state.jobs[i]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({required this.job});

  final RecommendedJob job;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        border: Border.all(color: AppColors.borderPrimary),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(job.title, style: AppTextStyles.body1Bold),
                    if (job.company.isNotEmpty)
                      Text(
                        job.company,
                        style: AppTextStyles.caption1.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bgBrandSecondary,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  '${job.score}%',
                  style: AppTextStyles.caption1Bold.copyWith(
                    color: AppColors.textBrandHover,
                  ),
                ),
              ),
            ],
          ),
          if (job.summary.isNotEmpty)
            Text(job.summary, style: AppTextStyles.caption1),
        ],
      ),
    );
  }
}
