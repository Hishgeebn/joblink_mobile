import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/job_listing_card.dart';
import '../../../../shared/widgets/status_tag.dart';
import '../../../../shared/widgets/tab_chips.dart';
import '../../data/application_repository.dart';
import '../../domain/application.dart';

class ApplicationsCubit
    extends SubmitCubit<({List<Application> items, int count})> {
  ApplicationsCubit(this._repository);

  final ApplicationRepository _repository;

  Future<void> load() => run(_repository.mine);
}

/// "CV явц хянах": each application with where it stands.
class ApplicationsPage extends StatelessWidget {
  const ApplicationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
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
          const AppBackBar(title: 'CV явц хянах'),
          Expanded(
            child:
                BlocBuilder<
                  ApplicationsCubit,
                  SubmitState<({List<Application> items, int count})>
                >(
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
                            caption: 'Нийт илгээсэн CV',
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TabChips(
                            labels: const ['Бүгд', 'Үзсэн', 'Үзээгүй'],
                            selected: _tab,
                            onChanged: (i) => setState(() => _tab = i),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          const SectionTitle('Илгээлтийн түүх'),
                          const SizedBox(height: AppSpacing.md),
                          if (state.status == SubmitStatus.failure)
                            EmptyState(
                              message: state.error!,
                              onRetry: cubit.load,
                            )
                          else if (data == null)
                            const Padding(
                              padding: EdgeInsets.all(AppSpacing.xxxl),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else if (shown.isEmpty)
                            const EmptyState(message: 'Илгээсэн CV алга.')
                          else
                            for (final (i, a) in shown.indexed) ...[
                              _ApplicationCard(
                                application: a,
                                initiallyOpen: i == 0,
                              ),
                              const SizedBox(height: AppSpacing.md),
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
                'Анкетын төлөв',
                style: AppTextStyles.body2Medium.copyWith(color: Colors.black),
              ),
              const Spacer(),
              StatusTag(
                label: a.statusLabel,
                color: a.isClosed
                    ? AppColors.textSecondary
                    : AppColors.successStrong,
                background: a.isClosed
                    ? AppColors.bgSecondary
                    : AppColors.bgSuccessPrimary,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                medium: true,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(a.jobTitle, style: AppTextStyles.caption1Medium),
              Text(a.company.name, style: AppTextStyles.caption2),
            ],
          ),
          const Divider(height: 1, color: AppColors.borderPrimary),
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
                  child: SvgPicture.asset(
                    AppAssets.workJob,
                    width: 24,
                    height: 24,
                  ),
                ),
                Expanded(
                  child: Text(
                    'Анкет №${a.id}',
                    style: AppTextStyles.caption1Medium,
                  ),
                ),
                if (a.score != null)
                  StatusTag(
                    label: '${a.score}% тохирол',
                    color: AppColors.textBrandStrong,
                    background: AppColors.actionBorderBrand,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    medium: true,
                  ),
                Icon(
                  _open ? Icons.expand_less : Icons.expand_more,
                  color: AppColors.textBrandStrong,
                ),
              ],
            ),
          ),
          if (_open) _Timeline(steps: a.steps),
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
          Row(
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
                          ? 'Одоо энэ шатанд'
                          : step.state == ProgressState.done
                          ? step.caption
                          : 'Хүлээгдэж байна',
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
