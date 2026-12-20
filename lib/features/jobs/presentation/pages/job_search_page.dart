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
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/job_listing_card.dart';
import '../../../../shared/widgets/status_tag.dart';
import '../../data/jobs_repository.dart';
import '../../domain/job.dart';
import '../../domain/job_filters.dart';
import '../cubit/job_search_cubit.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/save_button.dart';
import '../../../../core/l10n/tr.dart';
import '../../../../core/l10n/app_language.dart';

/// The "Ажил хайх" tab: search, filter, sort.
class JobSearchPage extends StatelessWidget {
  const JobSearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // A new language: a new cubit, so the content loads again, translated.
      key: ValueKey(AppLanguage.current),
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
    _debounce = Timer(const Duration(milliseconds: 400), () => _search(text));
  }

  /// Searches [text] unless it is what the list already shows (a trailing
  /// space, or the field submitted after the debounce fired).
  void _search(String text) {
    _debounce?.cancel();
    final cubit = context.read<JobSearchCubit>();
    if (text.trim() != cubit.state.query) cubit.search(query: text.trim());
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
                if (n.metrics.extentAfter < 400 && state.error == null) {
                  cubit.loadMore();
                }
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
                      value: tr('{0} ажлын зар', [state.count ?? '–']),
                      caption: state.sort == JobSort.match
                          ? tr('Танд тохирох {0} ажил байна', [
                              state.count ?? '–',
                            ])
                          : tr('Нийт {0} ажил байна', [state.count ?? '–']),
                    ),
                    // The search group has 8px of its own padding.
                    const SizedBox(height: AppSpacing.lg + AppSpacing.sm),
                    TextField(
                      controller: _query,
                      onChanged: _typed,
                      onSubmitted: _search,
                      textInputAction: TextInputAction.search,
                      style: AppTextStyles.caption1.copyWith(
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: AppColors.bgPrimary,
                        hintText: tr('Албан тушаал,компани,түлхүүр үг хайх'),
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
                                ? tr('Шүүлтүүр')
                                : tr('Шүүлтүүр ({0})', [chips.length]),
                            pop: chips.length,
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
                    AnimatedSize(
                      duration: Motion.reduced(context)
                          ? Duration.zero
                          : Motion.medium,
                      curve: Motion.enter,
                      alignment: Alignment.topCenter,
                      child: chips.isEmpty
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.lg,
                              ),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  spacing: AppSpacing.sm,
                                  children: [
                                    for (final (i, (label, remove))
                                        in chips.indexed)
                                      FadeSlideIn.staggered(
                                        key: ValueKey(label),
                                        index: i,
                                        offset: Offset.zero,
                                        scale: 0.85,
                                        duration: Motion.medium,
                                        child: _ActiveChip(
                                          label: label,
                                          onRemove: () => cubit.search(
                                            filters: remove(state.filters),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(height: AppSpacing.lg + AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            tr('{0} ажил олдлоо', [state.count ?? '–']),
                            style: AppTextStyles.body2Bold,
                          ),
                        ),
                        if (state.sort == JobSort.match)
                          Text(
                            tr('AI-ээр эрэмбэлсэн'),
                            style: AppTextStyles.caption1Medium.copyWith(
                              color: AppColors.textBrandStrong,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FadeSwitcher(child: _status(state, cubit)),
                    for (final (i, hit) in state.hits.indexed)
                      Padding(
                        key: ValueKey(hit.job.id),
                        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                        // Only the first screenful rises in; cards built
                        // later by scrolling or paging just appear.
                        child: i < Motion.maxStaggered
                            ? FadeSlideIn.staggered(index: i, child: _card(hit))
                            : _card(hit),
                      ),
                    if (state.hits.isNotEmpty)
                      FadeSwitcher(
                        child: state.loading
                            ? const Center(
                                key: ValueKey('more'),
                                child: Padding(
                                  padding: EdgeInsets.all(AppSpacing.lg),
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            : state.error != null
                            ? EmptyState(
                                key: const ValueKey('more-error'),
                                message: state.error!,
                                onRetry: cubit.retry,
                              )
                            : const SizedBox.shrink(key: ValueKey('idle')),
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

  Widget _card(JobHit hit) {
    final cubit = context.read<JobSearchCubit>();
    return Pressable(
      child: JobCard(
        hit: hit,
        onSave: () => cubit.toggleSaved(hit.job.id),
        onOpen: () async {
          await context.push(Routes.job(hit.job.id));
          // The bookmark or the application may have changed there.
          cubit.refreshJob(hit.job.id);
        },
      ),
    );
  }

  /// What shows in place of the cards: loading, a failure, or nothing found.
  Widget _status(JobSearchState state, JobSearchCubit cubit) {
    if (state.hits.isNotEmpty) return const SizedBox.shrink(key: ValueKey(0));
    if (state.error != null) {
      return EmptyState(
        key: const ValueKey('error'),
        message: state.error!,
        onRetry: cubit.retry,
      );
    }
    if (state.loading || state.hasMore) {
      return const Padding(
        key: ValueKey('loading'),
        padding: EdgeInsets.all(AppSpacing.xxxl),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return EmptyState(
      key: ValueKey('empty'),
      message: tr('Ажил олдсонгүй. Хайлт эсвэл шүүлтүүрээ өөрчлөөд үзээрэй.'),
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
      (tr(f.place!), (JobFilters x) => x.copyWith(place: () => null)),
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

/// A boxed "label ⌄" control ("Dropdown"). Pops when [pop] changes, e.g.
/// the filter count.
class _Dropdown extends StatelessWidget {
  const _Dropdown({required this.label, this.onTap, this.pop});

  final String label;
  final VoidCallback? onTap;
  final Object? pop;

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
            child: Align(
              alignment: Alignment.centerLeft,
              child: PopOnChange(
                trigger: pop,
                scale: 1.12,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption1.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
            ),
          ),
          appSvg(AppAssets.chevronDown, width: 16, height: 16),
        ],
      ),
    );
    return onTap == null
        ? box
        : Pressable(
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: box,
            ),
          );
  }
}

/// An active filter ("Chip", active, with ✕): tap to drop it.
class _ActiveChip extends StatelessWidget {
  const _ActiveChip({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tr('{0} хасах', [label]),
      excludeSemantics: true,
      child: Pressable(
        onTap: onRemove,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: AppSpacing.sm,
          ),
          decoration: ShapeDecoration(
            color: AppColors.btnPrimary,
            shape: const StadiumBorder(),
          ),
          child: Text(
            '$label  ✕',
            style: AppTextStyles.caption1Medium.copyWith(color: Colors.white),
          ),
        ),
      ),
    );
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
      featured: job.featured,
      meta: [
        (AppAssets.pinSm, job.place),
        (AppAssets.suitcaseCheckSm, job.workloadLabel),
      ],
      highlight: job.salary,
      tag: hit.score == null
          ? null
          : StatusTag(
              label: tr('Танд {0}% тохирно', [hit.score]),
              icon: AppAssets.sparkleBrandSm,
              color: AppColors.textBrandStrong,
              background: Colors.transparent,
            ),
      time: job.publishedAt == null ? '' : Fmt.ago(job.publishedAt!),
      buttonLabel: tr('Дэлгэрэнгүй үзэх'),
      outlinedButton: true,
      onPressed: onOpen,
    );
  }
}
