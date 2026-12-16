import 'package:cached_network_image/cached_network_image.dart';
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
import '../../../../shared/widgets/company_logo.dart';
import '../../../../shared/widgets/job_listing_card.dart';
import '../../domain/job.dart';
import '../cubit/job_detail_cubit.dart';

/// "Ажлын дэлгэрэнгүй": the job and its company, with save and apply.
class JobDetailPage extends StatelessWidget {
  const JobDetailPage({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => JobDetailCubit(getIt(), id)..load(),
      child: const _View(),
    );
  }
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<JobDetailCubit>();
    return BlocBuilder<JobDetailCubit, JobDetailState>(
      builder: (context, state) {
        final job = state.job;
        if (job == null) {
          return Scaffold(
            appBar: AppBar(backgroundColor: AppColors.bgPrimary),
            body: state.error != null
                ? EmptyState(message: state.error!, onRetry: cubit.load)
                : const Center(child: CircularProgressIndicator()),
          );
        }
        final company = state.company;
        final canApply = !state.applied && !job.pastDeadline;
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            backgroundColor: AppColors.bgPrimary,
            body: NestedScrollView(
              headerSliverBuilder: (context, _) => [
                SliverAppBar(
                  pinned: true,
                  expandedHeight: 157,
                  backgroundColor: AppColors.bgPrimary,
                  foregroundColor: company?.cover == null
                      ? AppColors.textPrimary
                      : Colors.white,
                  flexibleSpace: FlexibleSpaceBar(
                    background: company?.cover == null
                        ? ColoredBox(color: AppColors.bgBrandSecondary)
                        : CachedNetworkImage(
                            imageUrl: company!.cover!,
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 17,
                    ),
                    child: Row(
                      spacing: AppSpacing.sm,
                      children: [
                        CompanyLogo(
                          name: job.company.name,
                          url: company?.logo ?? job.company.logo,
                          size: 44,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: AppSpacing.xs,
                            children: [
                              Text(
                                company?.name ?? job.company.name,
                                style: AppTextStyles.body2Bold,
                              ),
                              if ((company?.tagline ?? '').isNotEmpty)
                                Text(
                                  company!.tagline,
                                  style: AppTextStyles.caption1.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPersistentHeader(pinned: true, delegate: _Tabs()),
              ],
              body: TabBarView(
                children: [
                  _JobTab(job: job),
                  company == null
                      ? const Center(child: CircularProgressIndicator())
                      : _CompanyTab(company: company),
                ],
              ),
            ),
            bottomNavigationBar: SafeArea(
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.borderPrimary),
                  ),
                ),
                child: Row(
                  spacing: AppSpacing.md,
                  children: [
                    SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: cubit.toggleSaved,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppColors.strokePrimary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                        ),
                        child: job.isSaved
                            ? appSvg(
                                AppAssets.bookmarkFilled,
                                width: 24,
                                height: 24,
                              )
                            : appSvg(
                                AppAssets.bookmarkButton,
                                width: 24,
                                height: 24,
                              ),
                      ),
                    ),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: FilledButton(
                          onPressed: canApply
                              ? () async {
                                  final applied = await context.push<bool>(
                                    Routes.apply(job.id),
                                    extra: job,
                                  );
                                  if (applied == true) cubit.markApplied();
                                }
                              : null,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.btnPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                          ),
                          child: Text(
                            state.applied
                                ? 'CV илгээсэн'
                                : job.pastDeadline
                                ? 'Хугацаа дууссан'
                                : 'CV илгээх',
                            style: AppTextStyles.body1.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Tabs extends SliverPersistentHeaderDelegate {
  @override
  double get minExtent => 44;
  @override
  double get maxExtent => 44;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => ColoredBox(
    color: AppColors.bgPrimary,
    child: TabBar(
      labelStyle: AppTextStyles.body2Medium,
      labelColor: AppColors.textPrimary,
      unselectedLabelColor: AppColors.textPrimary,
      indicatorColor: AppColors.strokePrimary,
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: Colors.transparent,
      tabs: const [
        Tab(text: 'Ажлын Зар'),
        Tab(text: 'Компанийн тухай'),
      ],
    ),
  );

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}

class _JobTab extends StatelessWidget {
  const _JobTab({required this.job});

  final Job job;

  @override
  Widget build(BuildContext context) {
    Widget section(String title, String body) => body.trim().isEmpty
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Text(title, style: AppTextStyles.body2Bold),
              Text(
                body.trim(),
                style: AppTextStyles.caption1.copyWith(
                  color: AppColors.textSecondaryHover,
                  height: 1.4,
                ),
              ),
            ],
          );
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(job.title, style: AppTextStyles.caption1Bold),
        if (job.salary.isNotEmpty)
          Text(
            job.salary,
            style: AppTextStyles.caption1.copyWith(
              color: AppColors.textBrandStrong,
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.lg,
          children: [
            section('Ажлын тухай', job.description),
            section('Үндсэн үүрэг:', job.duties),
            section('Ажлын байранд тавигдах шаардлага', job.requirements),
            section('Бидний санал болгох', job.benefits),
          ],
        ),
      ],
    );
  }
}

class _CompanyTab extends StatelessWidget {
  const _CompanyTab({required this.company});

  final CompanyProfile company;

  @override
  Widget build(BuildContext context) {
    Widget fact(String label, String value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption2.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Text(value.isEmpty ? '–' : value, style: AppTextStyles.caption2Bold),
      ],
    );
    Widget contact(String icon, String label, String value) => value.isEmpty
        ? const SizedBox.shrink()
        : Row(
            spacing: 10,
            children: [
              appSvg(icon, width: 24, height: 24),
              Expanded(child: fact(label, value)),
            ],
          );
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Text('Компанийн тухай', style: AppTextStyles.body2Bold),
              Text(
                company.description.isEmpty
                    ? 'Мэдээлэл оруулаагүй байна.'
                    : company.description,
                style: AppTextStyles.caption1.copyWith(
                  color: AppColors.textPrimary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.borderPrimary)),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.bgSecondary,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [
                Text('Товч мэдээлэл', style: AppTextStyles.body2Medium),
                Row(
                  spacing: 38,
                  children: [
                    Expanded(
                      child: fact(
                        'Компанийн хэмжээ',
                        companySizeLabels[company.size] ?? '',
                      ),
                    ),
                    Expanded(
                      child: fact(
                        'Байгуулагдсан',
                        company.foundedYear == null
                            ? ''
                            : '${company.foundedYear} он',
                      ),
                    ),
                  ],
                ),
                Row(
                  spacing: 38,
                  children: [
                    Expanded(child: fact('Салбар', company.industry)),
                    Expanded(
                      child: fact(
                        'Идэвхтэй зар',
                        '${company.openJobs} ажлын байр',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.borderPrimary)),
          ),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              Text('Холбоо барих мэдээлэл', style: AppTextStyles.body2Medium),
              Column(
                spacing: AppSpacing.sm,
                children: [
                  contact(AppAssets.location, 'Байршил', company.address),
                  contact(AppAssets.mailLine, 'И-мэйл', company.email),
                  contact(AppAssets.phoneLine, 'Утас', company.phone),
                  contact(AppAssets.web, 'Вебсайт', company.website),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
