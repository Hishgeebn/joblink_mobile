import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/job_listing_card.dart';
import '../../../../shared/widgets/status_tag.dart';
import '../../../../shared/widgets/tab_chips.dart';
import '../../domain/job.dart';
import '../cubit/recommended_cubit.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/save_button.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/l10n/tr.dart';
import '../../../../core/l10n/app_language.dart';

/// "AI санал болгосон ажил": jobs matched to the profile, best first.
class RecommendedJobsPage extends StatelessWidget {
  const RecommendedJobsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // A new language: a new cubit, so the content loads again, translated.
      key: ValueKey(AppLanguage.current),
      create: (_) => RecommendedCubit(getIt())..loadMore(),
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

  bool _shown(MatchedJob m) => switch (_tab) {
    1 => m.score >= 90,
    2 =>
      m.job.publishedAt != null &&
          DateTime.now().difference(m.job.publishedAt!).inDays < 7,
    _ => true,
  };

  Future<void> _filter() async {
    final cubit = context.read<RecommendedCubit>();
    final chosen = await showFilterSheet(
      context,
      initial: cubit.state.filters,
      countFor: cubit.countFor,
    );
    if (chosen != null) cubit.applyFilters(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RecommendedCubit>();
    return Scaffold(
      body: Column(
        children: [
          AppBackBar(title: tr('AI санал болгосон ажил')),
          Expanded(
            child: BlocBuilder<RecommendedCubit, RecommendedState>(
              builder: (context, state) {
                final shown = state.jobs.where(_shown).toList();
                return NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    // After a failed page, wait for the retry button rather
                    // than hammering the API on every scroll tick.
                    if (n.metrics.extentAfter < 300 && state.error == null) {
                      cubit.loadMore();
                    }
                    return false;
                  },
                  child: RefreshIndicator(
                    onRefresh: () => cubit.applyFilters(state.filters),
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.md,
                      ),
                      children: [
                        _MatchBanner(count: state.count),
                        const SizedBox(height: AppSpacing.md),
                        SectionTitle(
                          tr('Танд тохирох ажлууд'),
                          trailing: InkWell(
                            onTap: _filter,
                            child: Row(
                              spacing: AppSpacing.xs,
                              children: [
                                Text(
                                  state.filters.isEmpty
                                      ? tr('Шүүлтүүр')
                                      : tr('Шүүлтүүр •'),
                                  style: AppTextStyles.caption1.copyWith(
                                    color: AppColors.textBrandHover,
                                  ),
                                ),
                                appSvg(AppAssets.filter, width: 24, height: 24),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TabChips(
                          labels: [tr('Бүгд'), '90%', tr('Шинэ')],
                          selected: _tab,
                          onChanged: (i) => setState(() => _tab = i),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        FadeSwitcher(
                          child: state.error != null && state.jobs.isEmpty
                              ? EmptyState(
                                  key: const ValueKey('error'),
                                  message: state.error!,
                                  onRetry: () =>
                                      cubit.applyFilters(state.filters),
                                )
                              : state.jobs.isEmpty && state.loading
                              ? const Padding(
                                  key: ValueKey('loading'),
                                  padding: EdgeInsets.all(AppSpacing.xxxl),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              : shown.isEmpty
                              ? EmptyState(
                                  key: ValueKey('empty$_tab'),
                                  message: tr(
                                    'Тохирох ажил олдсонгүй. Шүүлтүүрээ өөрчлөх эсвэл ур чадвараа нэмээд үзээрэй.',
                                  ),
                                )
                              : Column(
                                  key: ValueKey('list$_tab'),
                                  spacing: AppSpacing.md,
                                  children: [
                                    for (final (i, m) in shown.indexed)
                                      FadeSlideIn.staggered(
                                        key: ValueKey(m.job.id),
                                        index: i % 20,
                                        child: _JobCard(match: m),
                                      ),
                                  ],
                                ),
                        ),
                        if (state.loading && state.jobs.isNotEmpty)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(AppSpacing.lg),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else if (state.error != null && state.jobs.isNotEmpty)
                          Center(
                            child: TextButton(
                              onPressed: cubit.loadMore,
                              child: Text(tr('Дахин оролдох')),
                            ),
                          ),
                      ],
                    ),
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

class _JobCard extends StatelessWidget {
  const _JobCard({required this.match});

  final MatchedJob match;

  @override
  Widget build(BuildContext context) {
    final m = match;
    return JobListingCard(
      title: m.job.title,
      company: m.job.company.name,
      logo: m.job.company.logo,
      featured: m.job.featured,
      trailing: SaveIcon(
        saved: m.job.isSaved,
        onTap: () => context.read<RecommendedCubit>().toggleSaved(m.job.id),
      ),
      meta: [
        (AppAssets.pinSm, m.job.place),
        (AppAssets.suitcaseCheckSm, m.job.workloadLabel),
      ],
      highlight: m.job.salary,
      tag: StatusTag(
        label: tr('Танд {0}% тохирно', [m.score]),
        icon: AppAssets.sparkleBrandSm,
        color: AppColors.textBrandStrong,
        background: Colors.transparent,
      ),
      time: m.job.publishedAt == null ? '' : Fmt.ago(m.job.publishedAt!),
      buttonLabel: tr('Дэлгэрэнгүй үзэх'),
      outlinedButton: true,
      onPressed: () => context.push(Routes.job(m.job.id)),
    );
  }
}

/// Brand card: "AI Career Match" with the number of matches.
class _MatchBanner extends StatelessWidget {
  const _MatchBanner({required this.count});

  final int? count;

  @override
  Widget build(BuildContext context) {
    final white = AppTextStyles.body1Bold.copyWith(color: Colors.white);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.bgContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              appSvg(AppAssets.sparkleGold, width: 24, height: 24),
              Text('AI Career Match', style: white),
            ],
          ),
          Text(tr('Танд тохирох ажлын байрууд'), style: white),
          Text(
            tr(
              'Таны CV, боловсрол, ур чадвар болон ажлын туршлагад үндэслэн санал болгож байна.',
            ),
            style: AppTextStyles.caption2.copyWith(color: Colors.white),
          ),
          PopOnChange(
            trigger: count,
            child: StatusTag(
              label: count == null ? '…' : tr('{0} тохирох ажил', [count]),
              color: AppColors.success,
              background: AppColors.bgSuccessPrimary,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              medium: true,
              radius: AppSpacing.xs,
            ),
          ),
        ],
      ),
    );
  }
}
