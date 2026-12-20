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
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/job_listing_card.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../../../shared/widgets/tab_chips.dart';
import '../../../jobs/data/jobs_repository.dart';
import '../../../jobs/domain/job.dart';
import '../../../jobs/presentation/pages/job_search_page.dart';
import '../cubit/saved_jobs_cubit.dart';
import '../widgets/animated_removal.dart';
import '../../../../shared/widgets/refresh_on_tab_return.dart';
import '../../../../core/l10n/tr.dart';
import '../../../../core/l10n/app_language.dart';

/// The "Хадгалсан" tab: bookmarked jobs, searchable.
class SavedJobsPage extends StatelessWidget {
  const SavedJobsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // A new language: a new cubit, so the content loads again, translated.
      key: ValueKey(AppLanguage.current),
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

  /// Jobs folding away before they leave the list.
  final _removing = <int, Job>{};

  bool _matches(Job j) {
    final q = _query.trim().toLowerCase();
    return q.isEmpty ||
        j.title.toLowerCase().contains(q) ||
        j.company.name.toLowerCase().contains(q);
  }

  void _unsave(Job job) {
    if (_removing.containsKey(job.id)) return;
    setState(() => _removing[job.id] = job);
  }

  void _removed(Job job) {
    if (_removing.remove(job.id) != null) {
      context.read<SavedJobsCubit>().unsave(job);
    }
  }

  /// A filter change can hide a card mid-fold, so its animation never ends:
  /// finish those removals at once.
  void _filter(VoidCallback change) {
    _removing.values.toList().forEach(_removed);
    setState(change);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SavedJobsCubit>();
    return RefreshOnTabReturn(
      // Saved or unsaved from the search or a job page meanwhile.
      path: Routes.saved,
      onReturn: cubit.load,
      child: Scaffold(
        body: Column(
          children: [
            AppBackBar(title: tr('Хадгалсан'), showBack: false),
            Expanded(
              child: BlocConsumer<SavedJobsCubit, SubmitState<List<Job>>>(
                // A failed refresh or unsave keeps the list; say why.
                listenWhen: (a, b) =>
                    b.status == SubmitStatus.failure &&
                    b.data != null &&
                    (a.status != b.status || a.error != b.error),
                listener: (context, state) => context.showMessage(state.error!),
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
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.xl,
                        AppSpacing.lg,
                        AppSpacing.lg,
                      ),
                      children: [
                        _SearchField(
                          onChanged: (v) => _filter(() => _query = v),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TabChips(
                          labels: [
                            tr('Бүгд {0}', [tabs[0].length]),
                            tr('Шинэ {0}', [tabs[1].length]),
                            tr('Хугацаа дуусах гэж буй {0}', [tabs[2].length]),
                          ],
                          selected: _tab,
                          onChanged: (i) => _filter(() => _tab = i),
                          // White pills with primary text on this screen.
                          inactiveColor: AppColors.bgPrimary,
                          inactiveTextColor: AppColors.textPrimary,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        FadeSwitcher(
                          child: state.data == null
                              ? state.status == SubmitStatus.failure
                                    ? EmptyState(
                                        key: const ValueKey('error'),
                                        message: state.error!,
                                        onRetry: cubit.load,
                                      )
                                    : const Padding(
                                        key: ValueKey('loading'),
                                        padding: EdgeInsets.all(
                                          AppSpacing.xxxl,
                                        ),
                                        child: Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      )
                              : shown.isEmpty
                              ? EmptyState(
                                  key: const ValueKey('empty'),
                                  message: state.data!.isEmpty
                                      ? tr(
                                          'Хадгалсан ажил алга. Ажлын зар дээрх тэмдэг дээр дарж хадгална.',
                                        )
                                      : tr('Энд тохирох ажил алга.'),
                                )
                              : Column(
                                  key: const ValueKey('list'),
                                  children: [
                                    for (final (i, job) in shown.indexed)
                                      AnimatedRemoval(
                                        key: ValueKey(job.id),
                                        removing: _removing.containsKey(job.id),
                                        onRemoved: () => _removed(job),
                                        child: FadeSlideIn.staggered(
                                          index: i,
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: AppSpacing.lg,
                                            ),
                                            child: Pressable(
                                              child: JobCard(
                                                hit: JobHit(job),
                                                onSave: () => _unsave(job),
                                                onOpen: () => context.push(
                                                  Routes.job(job.id),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                        ),
                      ],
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

/// "Searchfield": grey, outlined, with the search glass on the right.
class _SearchField extends StatelessWidget {
  const _SearchField({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      style: AppTextStyles.body2Medium,
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppColors.bgSecondary,
        hintText: tr('Хадгалсан ажлаас хайх'),
        hintStyle: AppTextStyles.body2Medium.copyWith(
          color: AppColors.textTertiary,
        ),
        suffixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: appSvg(AppAssets.searchSm, width: 18, height: 18),
        ),
        suffixIconConstraints: const BoxConstraints(minHeight: 18),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: AppColors.textTertiary),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: AppColors.actionPrimary),
        ),
      ),
    );
  }
}
