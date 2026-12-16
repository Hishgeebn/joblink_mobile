import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/job_listing_card.dart';
import '../../../../shared/widgets/tab_chips.dart';
import '../../../jobs/data/jobs_repository.dart';
import '../../../jobs/domain/job.dart';
import '../../../jobs/presentation/pages/job_search_page.dart';
import '../cubit/saved_jobs_cubit.dart';

/// The "Хадгалсан" tab: bookmarked jobs, searchable.
class SavedJobsPage extends StatelessWidget {
  const SavedJobsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SavedJobsCubit(getIt())..load(),
      child: const _View(),
    );
  }
}

class _View extends StatefulWidget {
  const _View();

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  int _tab = 0;
  String _query = '';

  bool _matches(Job j) {
    final q = _query.trim().toLowerCase();
    return q.isEmpty ||
        j.title.toLowerCase().contains(q) ||
        j.company.name.toLowerCase().contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SavedJobsCubit>();
    return Scaffold(
      body: Column(
        children: [
          const AppBackBar(title: 'Хадгалсан', showBack: false),
          Expanded(
            child: BlocBuilder<SavedJobsCubit, SubmitState<List<Job>>>(
              builder: (context, state) {
                final all = (state.data ?? const <Job>[])
                    .where(_matches)
                    .toList();
                final tabs = [
                  all,
                  all.where((j) => j.isNew).toList(),
                  all.where((j) => j.closingSoon).toList(),
                ];
                final shown = tabs[_tab];
                return RefreshIndicator(
                  onRefresh: cubit.load,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    children: [
                      TextField(
                        onChanged: (v) => setState(() => _query = v),
                        style: AppTextStyles.body2Medium,
                        decoration: InputDecoration(
                          isDense: true,
                          filled: true,
                          fillColor: AppColors.bgSecondary,
                          hintText: 'Хадгалсан ажлаас хайх',
                          hintStyle: AppTextStyles.body2Medium.copyWith(
                            color: AppColors.textTertiary,
                          ),
                          suffixIcon: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                            ),
                            child: appSvg(
                              AppAssets.searchSm,
                              width: 18,
                              height: 18,
                            ),
                          ),
                          suffixIconConstraints: const BoxConstraints(
                            minHeight: 18,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: 12,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            borderSide: BorderSide(
                              color: AppColors.textTertiary,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            borderSide: BorderSide(
                              color: AppColors.actionPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TabChips(
                        labels: [
                          'Бүгд ${tabs[0].length}',
                          'Шинэ ${tabs[1].length}',
                          'Хугацаа дуусах гэж буй ${tabs[2].length}',
                        ],
                        selected: _tab,
                        onChanged: (i) => setState(() => _tab = i),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (state.status == SubmitStatus.failure &&
                          state.data == null)
                        EmptyState(message: state.error!, onRetry: cubit.load)
                      else if (state.data == null)
                        const Padding(
                          padding: EdgeInsets.all(AppSpacing.xxxl),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (shown.isEmpty)
                        EmptyState(
                          message: (state.data ?? const []).isEmpty
                              ? 'Хадгалсан ажил алга. Ажлын зар дээрх тэмдэг дээр дарж хадгална.'
                              : 'Энд тохирох ажил алга.',
                        )
                      else
                        for (final job in shown) ...[
                          JobCard(
                            hit: JobHit(job),
                            onSave: () => cubit.unsave(job),
                            onOpen: () async {
                              await context.push(Routes.job(job.id));
                              cubit.load();
                            },
                          ),
                          const SizedBox(height: AppSpacing.lg),
                        ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
