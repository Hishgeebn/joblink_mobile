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
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/company_logo.dart';
import '../../../../shared/widgets/job_listing_card.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/job.dart';
import '../cubit/job_detail_cubit.dart';
import '../widgets/report_job_sheet.dart';
import '../../../../core/l10n/tr.dart';
import '../../../../core/l10n/app_language.dart';

/// "Ажлын дэлгэрэнгүй": the job and its company, with save and apply.
class JobDetailPage extends StatelessWidget {
  const JobDetailPage({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // A new language: a new cubit, so the content loads again, translated.
      key: ValueKey(AppLanguage.current),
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
        return FadeSwitcher(
          child: job == null
              ? _loading(state, cubit)
              : _loaded(context, state, cubit, job),
        );
      },
    );
  }

  Widget _loading(JobDetailState state, JobDetailCubit cubit) => Scaffold(
    key: const ValueKey('loading'),
    appBar: AppBar(backgroundColor: AppColors.bgPrimary),
    body: state.error != null
        ? EmptyState(message: state.error!, onRetry: cubit.load)
        : const Center(child: CircularProgressIndicator()),
  );

  Widget _loaded(
    BuildContext context,
    JobDetailState state,
    JobDetailCubit cubit,
    Job job,
  ) {
    final company = state.company;
    final canApply = !state.applied && !job.pastDeadline;
    return DefaultTabController(
      key: const ValueKey('job'),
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
              actions: [_MoreMenu(jobId: job.id)],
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
              _JobTab(job: job, company: company),
              FadeSwitcher(
                child: company != null
                    ? _CompanyTab(
                        key: const ValueKey('company'),
                        company: company,
                      )
                    : state.error != null
                    ? EmptyState(
                        key: const ValueKey('error'),
                        message: state.error!,
                        onRetry: cubit.load,
                      )
                    : job.company.slug.isEmpty
                    ? EmptyState(
                        key: ValueKey('none'),
                        message: tr('Мэдээлэл оруулаагүй байна.'),
                      )
                    : const Center(
                        key: ValueKey('loading'),
                        child: CircularProgressIndicator(),
                      ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.borderPrimary)),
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
                    child: Semantics(
                      label: job.isSaved
                          ? tr('Хадгалсанаас хасах')
                          : tr('Хадгалах'),
                      child: PopOnChange(
                        trigger: job.isSaved,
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
                      child: FadeSwitcher(
                        alignment: Alignment.center,
                        child: Text(
                          state.applied
                              ? tr('CV илгээсэн')
                              : job.pastDeadline
                              ? tr('Хугацаа дууссан')
                              : tr('CV илгээх'),
                          key: ValueKey(state.applied),
                          style: AppTextStyles.body1.copyWith(
                            color: Colors.white,
                          ),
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
  }
}

/// The app bar's "⋮" menu: "Мэдэгдэх" opens the report sheet. Only job
/// seekers report jobs, so another role (an HR account) gets no menu.
class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.jobId});

  final int jobId;

  Future<void> _report(BuildContext context) async {
    if (!context.read<AuthCubit>().state.isAuthenticated) {
      context.go(Routes.signIn);
      return;
    }
    final sent = await showReportJobSheet(context, jobId: jobId);
    if (sent == true && context.mounted) {
      context.showMessage(tr('Мэдэгдэл илгээгдлээ. Баярлалаа!'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = context.select((AuthCubit c) => c.state.user?.role);
    if (role != null && role != 'seeker') return const SizedBox.shrink();
    return PopupMenuButton<String>(
      tooltip: tr('Бусад үйлдэл'),
      icon: const Icon(Icons.more_vert),
      onSelected: (_) => _report(context),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'report',
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              Icon(
                Icons.outlined_flag,
                size: 20,
                color: AppColors.textSecondary,
              ),
              Text(tr('Мэдэгдэх'), style: AppTextStyles.body2Medium),
            ],
          ),
        ),
      ],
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
      tabs: [
        Tab(text: tr('Ажлын Зар')),
        Tab(text: tr('Компанийн тухай')),
      ],
    ),
  );

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}

class _JobTab extends StatelessWidget {
  const _JobTab({required this.job, this.company});

  final Job job;
  final CompanyProfile? company;

  @override
  Widget build(BuildContext context) {
    Widget section(String title, String body) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Text(title, style: AppTextStyles.body2Bold),
        Text(
          body.trim(),
          style: AppTextStyles.caption1.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
    final benefits = _tagLines(job.benefits);
    final details = [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Text(
            job.title,
            style: AppTextStyles.caption1Bold.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          if (job.salary.isNotEmpty)
            Text(
              job.salary,
              style: AppTextStyles.caption1.copyWith(
                color: AppColors.textBrand,
              ),
            ),
        ],
      ),
      if (job.description.trim().isNotEmpty)
        section(tr('Ажлын тухай'), job.description),
      if (job.duties.trim().isNotEmpty)
        section(tr('Үндсэн үүрэг:'), job.duties),
      if (job.requirements.trim().isNotEmpty)
        section(tr('Ажлын байранд тавигдах шаардлага'), job.requirements),
      if (benefits == null && job.benefits.trim().isNotEmpty)
        section(tr('Хангамж Урамшуулал'), job.benefits),
    ];
    final blocks = [
      Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.md,
          children: details,
        ),
      ),
      if (job.skills.isNotEmpty)
        _TagSection(title: tr('Шаардлагатай Ур Чадварууд'), tags: job.skills),
      if (benefits != null)
        _TagSection(title: tr('Хангамж Урамшуулал'), tags: benefits),
      if (company case final c? when c.hasContacts) _Contacts(company: c),
    ];
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        for (final (i, block) in blocks.indexed)
          FadeSlideIn.staggered(index: i, child: block),
      ],
    );
  }

  /// The benefits as tags when they are a list of short items, one a line
  /// ("Хоол", "Чөлөө"); null when they read as prose.
  static List<String>? _tagLines(String text) {
    final lines = [
      for (final l in text.split(RegExp(r'[\n,;]')))
        if (l.trim().replaceFirst(RegExp(r'^[-•*]\s*'), '') case final t
            when t.isNotEmpty)
          t,
    ];
    if (lines.isEmpty || lines.any((l) => l.length > 32)) return null;
    return lines;
  }
}

/// A bordered section of solid brand tags ("Шаардлагатай Ур Чадварууд").
class _TagSection extends StatelessWidget {
  const _TagSection({required this.title, required this.tags});

  final String title;
  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.borderPrimary)),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Text(title, style: AppTextStyles.body2Medium),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final (i, tag) in tags.indexed)
                FadeSlideIn.staggered(
                  index: i,
                  base: Motion.fast,
                  offset: Offset.zero,
                  scale: 0.85,
                  duration: Motion.medium,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.bgBrandSolidHover,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Text(
                      tag,
                      style: AppTextStyles.caption1.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Холбоо барих мэдээлэл": address, e-mail, phone and website, each shown
/// only when the company gave it.
class _Contacts extends StatelessWidget {
  const _Contacts({required this.company});

  final CompanyProfile company;

  @override
  Widget build(BuildContext context) {
    Widget contact(String icon, String label, String value) => value.isEmpty
        ? const SizedBox.shrink()
        : Row(
            spacing: 10,
            children: [
              appSvg(icon, width: 24, height: 24),
              Expanded(
                child: _Fact(label: label, value: value),
              ),
            ],
          );
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.borderPrimary)),
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Text(tr('Холбоо барих мэдээлэл'), style: AppTextStyles.body2Medium),
          Column(
            spacing: AppSpacing.sm,
            children: [
              contact(AppAssets.location, tr('Байршил'), company.address),
              contact(AppAssets.mailLine, tr('И-мэйл'), company.email),
              contact(AppAssets.phoneLine, tr('Утас'), company.phone),
              contact(AppAssets.web, tr('Вебсайт'), company.website),
            ],
          ),
        ],
      ),
    );
  }
}

/// A small grey label over a bold value.
class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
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
  }
}

class _CompanyTab extends StatelessWidget {
  const _CompanyTab({super.key, required this.company});

  final CompanyProfile company;

  @override
  Widget build(BuildContext context) {
    Widget fact(String label, String value) =>
        _Fact(label: label, value: value);
    final blocks = [
      Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.sm,
          children: [
            Text(tr('Компанийн тухай'), style: AppTextStyles.body2Bold),
            Text(
              company.description.isEmpty
                  ? tr('Мэдээлэл оруулаагүй байна.')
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
              Text(tr('Товч мэдээлэл'), style: AppTextStyles.body2Medium),
              Row(
                spacing: 38,
                children: [
                  Expanded(
                    child: fact(
                      tr('Компанийн хэмжээ'),
                      companySizeLabels[company.size] ?? '',
                    ),
                  ),
                  Expanded(
                    child: fact(
                      tr('Байгуулагдсан'),
                      company.foundedYear == null
                          ? ''
                          : tr('{0} он', [company.foundedYear]),
                    ),
                  ),
                ],
              ),
              Row(
                spacing: 38,
                children: [
                  Expanded(child: fact(tr('Салбар:'), company.industry)),
                  Expanded(
                    child: fact(
                      tr('Идэвхтэй зар'),
                      tr('{0} ажлын байр', [company.openJobs]),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      if (company.hasContacts) _Contacts(company: company),
    ];
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        for (final (i, block) in blocks.indexed)
          FadeSlideIn.staggered(index: i, child: block),
      ],
    );
  }
}

extension on CompanyProfile {
  bool get hasContacts =>
      [address, email, phone, website].any((v) => v.isNotEmpty);
}
