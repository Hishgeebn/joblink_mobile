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
import '../../../../shared/widgets/status_tag.dart';
import '../../../../shared/widgets/tab_chips.dart';
import '../../domain/application.dart';
import '../cubit/application_cubits.dart';
import '../widgets/application_widgets.dart';
import '../../../../core/l10n/tr.dart';
import '../../../../core/l10n/app_language.dart';

/// "CV явц хянах": each application with where it stands.
class ApplicationsPage extends StatelessWidget {
  const ApplicationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // A new language: a new cubit, so the content loads again, translated.
      key: ValueKey(AppLanguage.current),
      create: (_) => ApplicationsCubit(getIt())..load(),
      child: const _ApplicationsView(),
    );
  }
}

class _ApplicationsView extends StatefulWidget {
  const _ApplicationsView();

  @override
  State<_ApplicationsView> createState() => _ApplicationsViewState();
}

class _ApplicationsViewState extends State<_ApplicationsView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ApplicationsCubit>();
    return Scaffold(
      body: Column(
        children: [
          AppBackBar(title: tr('CV явц хянах')),
          Expanded(
            child:
                BlocConsumer<ApplicationsCubit, SubmitState<ApplicationList>>(
                  // A failed refresh keeps the list; say why in a snackbar.
                  listenWhen: (_, s) =>
                      s.status == SubmitStatus.failure && s.data != null,
                  listener: (context, state) =>
                      context.showMessage(state.error!),
                  builder: (context, state) {
                    final data = state.data;
                    final shown = (data?.items ?? const <Application>[])
                        .where(
                          (a) => switch (_tab) {
                            1 => a.seen,
                            2 => !a.seen,
                            _ => true,
                          },
                        )
                        .toList();
                    final Widget body;
                    if (data == null && state.status == SubmitStatus.failure) {
                      body = EmptyState(
                        key: const ValueKey('error'),
                        message: state.error!,
                        onRetry: cubit.load,
                      );
                    } else if (data == null) {
                      body = const Padding(
                        key: ValueKey('loading'),
                        padding: EdgeInsets.all(AppSpacing.xxxl),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    } else if (shown.isEmpty) {
                      body = EmptyState(
                        key: ValueKey('empty$_tab'),
                        message: tr('Илгээсэн CV алга.'),
                      );
                    } else {
                      body = Column(
                        key: ValueKey('list$_tab'),
                        spacing: AppSpacing.md,
                        children: [
                          for (final (i, a) in shown.indexed)
                            FadeSlideIn.staggered(
                              key: ValueKey(a.id),
                              index: i,
                              child: _ApplicationCard(
                                application: a,
                                initiallyOpen: i == 0,
                              ),
                            ),
                        ],
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: cubit.load,
                      child: ListView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                        children: [
                          CountCard(
                            value: '${data?.count ?? '–'}',
                            caption: tr('Нийт илгээсэн CV'),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TabChips(
                            labels: [tr('Бүгд'), tr('Үзсэн'), tr('Үзээгүй')],
                            selected: _tab,
                            onChanged: (i) => setState(() => _tab = i),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SectionTitle(tr('Илгээлтийн түүх')),
                          const SizedBox(height: AppSpacing.md),
                          FadeSwitcher(child: body),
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

class _ApplicationCard extends StatefulWidget {
  const _ApplicationCard({
    required this.application,
    required this.initiallyOpen,
  });

  final Application application;
  final bool initiallyOpen;

  @override
  State<_ApplicationCard> createState() => _ApplicationCardState();
}

class _ApplicationCardState extends State<_ApplicationCard> {
  late bool _open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final a = widget.application;
    final reduced = Motion.reduced(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 19,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            children: [
              Text(
                tr('Анкетын төлөв'),
                style: AppTextStyles.body2Medium.copyWith(
                  color: AppColors.onSurface,
                ),
              ),
              const Spacer(),
              ApplicationStatusTag(application: a),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(a.jobTitle, style: AppTextStyles.caption1Medium),
              Text(a.company.name, style: AppTextStyles.caption2),
            ],
          ),
          Divider(height: 1, color: AppColors.borderPrimary),
          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.actionBorderBrand,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: appSvg(AppAssets.workJob, width: 24, height: 24),
                ),
                Expanded(
                  child: Text(
                    tr('Анкет №{0}', [a.id]),
                    style: AppTextStyles.caption1Medium,
                  ),
                ),
                if (a.score != null)
                  StatusTag(
                    label: tr('{0}% тохирол', [a.score]),
                    color: AppColors.textBrandStrong,
                    background: AppColors.actionBorderBrand,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    medium: true,
                  ),
                AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: reduced ? Duration.zero : Motion.medium,
                  curve: Motion.enter,
                  child: Icon(
                    Icons.expand_more,
                    color: AppColors.textBrandStrong,
                  ),
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: reduced ? Duration.zero : Motion.medium,
            curve: Motion.enter,
            alignment: Alignment.topCenter,
            child: _open
                ? _Timeline(steps: a.steps)
                : const SizedBox(width: double.infinity),
          ),
          ArrowLinkButton(
            label: tr('Анкетын дэлгэрэнгүй харах'),
            onPressed: () => context.push(Routes.application(a.id)),
          ),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.steps});

  final List<ApplicationStep> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, step) in steps.indexed) ...[
          FadeSlideIn.staggered(
            index: i,
            offset: const Offset(0, 8),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                SizedBox(
                  width: 28,
                  child: Center(
                    child: Text('${i + 1}', style: AppTextStyles.body1Bold),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(step.title, style: AppTextStyles.body1Medium),
                      Text(
                        step.state == ProgressState.current
                            ? tr('Одоо энэ шатанд')
                            : step.state == ProgressState.done
                            ? step.caption
                            : tr('Хүлээгдэж байна'),
                        style: AppTextStyles.caption2.copyWith(
                          color: step.state == ProgressState.current
                              ? AppColors.textBrandStrong
                              : AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (i < steps.length - 1)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13),
              child: Row(
                spacing: AppSpacing.xl,
                children: [
                  Container(
                    width: 2,
                    height: 60,
                    color: AppColors.fgSecondaryHover,
                  ),
                  if (step.state != ProgressState.waiting)
                    StatusTag(
                      label: step.caption,
                      color: step.state == ProgressState.done
                          ? AppColors.successStrong
                          : AppColors.textBrandStrong,
                      background: step.state == ProgressState.done
                          ? AppColors.bgSuccessPrimary
                          : AppColors.actionBorderBrand,
                      medium: true,
                    ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
