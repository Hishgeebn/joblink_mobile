import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/job_listing_card.dart';
import '../../../../shared/widgets/status_tag.dart';
import '../../data/jobs_repository.dart';
import '../../domain/job.dart';
import '../../domain/job_filters.dart';
import '../cubit/job_search_cubit.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/save_button.dart';

/// The "Ажил хайх" tab: search, filter, sort.
class JobSearchPage extends StatelessWidget {
  const JobSearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => JobSearchCubit(getIt())..loadMore(),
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
  final _query = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _typed(String text) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => context.read<JobSearchCubit>().search(query: text.trim()),
    );
  }

  Future<void> _filter() async {
    final cubit = context.read<JobSearchCubit>();
    final chosen = await showFilterSheet(
      context,
      initial: cubit.state.filters,
      countFor: cubit.countFor,
    );
    if (chosen != null) cubit.search(filters: chosen);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<JobSearchCubit>();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<JobSearchCubit, JobSearchState>(
          builder: (context, state) {
            final chips = _activeChips(state.filters);
            return NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n.metrics.extentAfter < 400) cubit.loadMore();
                return false;
              },
              child: RefreshIndicator(
                onRefresh: () => cubit.search(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.xl,
                  ),
                  children: [
                    CountCard(
                      value: '${state.count ?? '–'} ажлын зар',
                      caption: state.sort == JobSort.match
                          ? 'Танд тохирох ${state.count ?? '–'} ажил байна'
                          : 'Нийт ${state.count ?? '–'} ажил байна',
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextField(
                      controller: _query,
                      onChanged: _typed,
                      textInputAction: TextInputAction.search,
                      style: AppTextStyles.caption1.copyWith(
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: AppColors.bgPrimary,
                        hintText: 'Албан тушаал, компани, түлхүүр үг хайх',
                        hintStyle: AppTextStyles.caption1.copyWith(
                          color: AppColors.textTertiary,
                        ),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                          child: appSvg(
                            AppAssets.search,
                            width: 24,
                            height: 24,
                          ),
                        ),
                        prefixIconConstraints: const BoxConstraints(
                          minHeight: 24,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          borderSide: BorderSide(
                            color: AppColors.borderPrimary,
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
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      spacing: AppSpacing.sm,
                      children: [
                        Expanded(
                          child: _Dropdown(
                            label: chips.isEmpty
                                ? 'Шүүлтүүр'
                                : 'Шүүлтүүр (${chips.length})',
                            onTap: _filter,
                          ),
                        ),
                        Expanded(
                          child: PopupMenuButton<JobSort>(
                            initialValue: state.sort,
                            onSelected: (s) => cubit.search(sort: s),
                            itemBuilder: (_) => [
                              for (final s in JobSort.values)
                                PopupMenuItem(value: s, child: Text(s.label)),
                            ],
                            child: _Dropdown(label: state.sort.label),
                          ),
                        ),
                      ],
                    ),
                    if (chips.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          spacing: AppSpacing.sm,
                          children: [
                            for (final (label, remove) in chips)
                              ActionChip(
                                label: Text(
                                  '$label  ✕',
                                  style: AppTextStyles.caption1Medium.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                                backgroundColor: AppColors.btnPrimary,
                                side: BorderSide.none,
                                shape: const StadiumBorder(),
                                onPressed: () => cubit.search(
                                  filters: remove(state.filters),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${state.count ?? '–'} ажил олдлоо',
                            style: AppTextStyles.body2Bold,
                          ),
                        ),
                        if (state.sort == JobSort.match)
                          Text(
                            'AI-ээр эрэмбэлсэн',
                            style: AppTextStyles.caption1Medium.copyWith(
                              color: AppColors.textBrandStrong,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (state.error != null && state.hits.isEmpty)
                      EmptyState(
                        message: state.error!,
                        onRetry: () => cubit.search(),
                      )
                    else if (state.hits.isEmpty && state.loading)
                      const Padding(
                        padding: EdgeInsets.all(AppSpacing.xxxl),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (state.hits.isEmpty)
                      const EmptyState(
                        message: 'Ажил олдсонгүй. Хайлт эсвэл шүүлтүүрээ өөрчлөөд үзээрэй.',
                      )
                    else
                      for (final hit in state.hits) ...[
                        JobCard(
                          hit: hit,
                          onSave: () => cubit.toggleSaved(hit.job.id),
                          onOpen: () async {
                            await context.push(Routes.job(hit.job.id));
                            cubit.search(); // saved / applied may have changed
                          },
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                    if (state.loading && state.hits.isNotEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.lg),
                          child: CircularProgressIndicator(),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// One removable chip per active choice.
  List<(String, JobFilters Function(JobFilters))> _activeChips(
    JobFilters f,
  ) => [
    for (final c in f.categories)
      (
        categoryLabels[c] ?? c,
        (JobFilters x) => x.copyWith(categories: {...x.categories}..remove(c)),
      ),
    if ((f.salaryMin ?? 0) > 0 ||
        (f.salaryMax ?? salaryCeiling) < salaryCeiling)
      (
        '${Fmt.money(f.salaryMin ?? 0)}–${Fmt.money(f.salaryMax ?? salaryCeiling)}',
        (JobFilters x) => JobFilters(
          categories: x.categories,
          place: x.place,
          workload: x.workload,
          experience: x.experience,
        ),
      ),
    if (f.place != null)
      (f.place!, (JobFilters x) => x.copyWith(place: () => null)),
    if (f.workload != null)
      (
        workloadLabels[f.workload] ?? '',
        (JobFilters x) => x.copyWith(workload: () => null),
      ),
    for (final e in f.experience)
      (
        experienceLabels[e] ?? e,
        (JobFilters x) => x.copyWith(experience: {...x.experience}..remove(e)),
      ),
  ];
}

/// A boxed "label ⌄" control ("Dropdown").
class _Dropdown extends StatelessWidget {
  const _Dropdown({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        border: Border.all(color: AppColors.borderPrimary),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.caption1.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ),
          appSvg(AppAssets.chevronDown, width: 16, height: 16),
        ],
      ),
    );
    return onTap == null ? box : InkWell(onTap: onTap, child: box);
  }
}

/// A job in the search list.
class JobCard extends StatelessWidget {
  const JobCard({
    super.key,
    required this.hit,
    required this.onSave,
    required this.onOpen,
  });

  final JobHit hit;
  final VoidCallback onSave;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final job = hit.job;
    return JobListingCard(
      title: job.title,
      company: job.company.name,
      logo: job.company.logo,
      trailing: SaveIcon(saved: job.isSaved, onTap: onSave),
      meta: [
        (AppAssets.pinSm, job.place),
        (AppAssets.suitcaseCheckSm, job.workloadLabel),
      ],
      highlight: job.salary,
      tag: hit.score == null
          ? null
          : StatusTag(
              label: 'Танд ${hit.score}% тохирно',
              icon: AppAssets.sparkleBrandSm,
              color: AppColors.textBrandStrong,
              background: Colors.transparent,
            ),
      time: job.publishedAt == null ? '' : Fmt.ago(job.publishedAt!),
      buttonLabel: 'Дэлгэрэнгүй үзэх',
      outlinedButton: true,
      onPressed: onOpen,
    );
  }
}
