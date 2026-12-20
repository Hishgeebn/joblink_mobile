import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/job_listing_card.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../domain/application.dart';
import '../cubit/application_cubits.dart';
import '../widgets/application_widgets.dart';
import '../../../../core/l10n/tr.dart';
import '../../../../core/l10n/app_language.dart';

/// "Application Details": the job, the application's facts, what was sent,
/// the timeline and a way to reach the company.
class ApplicationDetailPage extends StatelessWidget {
  const ApplicationDetailPage({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // A new language: a new cubit, so the content loads again, translated.
      key: ValueKey(AppLanguage.current),
      create: (_) => ApplicationDetailCubit(getIt(), getIt(), id)..load(),
      child: Scaffold(
        body: Column(
          children: [
            AppBackBar(title: tr('Анкетын дэлгэрэнгүй')),
            Expanded(
              child:
                  BlocBuilder<
                    ApplicationDetailCubit,
                    SubmitState<ApplicationDetail>
                  >(
                    builder: (context, state) {
                      final data = state.data;
                      final cubit = context.read<ApplicationDetailCubit>();
                      return FadeSwitcher(
                        child: state.status == SubmitStatus.failure
                            ? EmptyState(
                                key: const ValueKey('error'),
                                message: state.error!,
                                onRetry: cubit.load,
                              )
                            : data == null
                            ? const Center(
                                key: ValueKey('loading'),
                                child: CircularProgressIndicator(),
                              )
                            : RefreshIndicator(
                                key: const ValueKey('content'),
                                onRefresh: cubit.load,
                                child: _Sections(detail: data),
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

class _Sections extends StatelessWidget {
  const _Sections({required this.detail});

  final ApplicationDetail detail;

  Future<void> _open(BuildContext context, Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) context.showMessage(tr('Нээж чадсангүй.'));
  }

  @override
  Widget build(BuildContext context) {
    final a = detail.application;
    final job = detail.job;
    final company = detail.company;
    final contact = company == null
        ? null
        : company.email.isNotEmpty
        ? Uri(scheme: 'mailto', path: company.email)
        : company.phone.isNotEmpty
        ? Uri(scheme: 'tel', path: company.phone)
        : null;

    final sections = <Widget>[
      _Card(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                19,
                AppSpacing.lg,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.xs),
                        child: Text(
                          tr('Анкетын төлөв'),
                          style: AppTextStyles.body2Medium.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                      const Spacer(),
                      ApplicationStatusTag(application: a),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.jobTitle, style: AppTextStyles.body1Bold),
                      Text(
                        a.company.name,
                        style: AppTextStyles.caption1.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 1, color: AppColors.borderPrimary),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: _Facts([
                if (job != null && job.place.isNotEmpty)
                  (tr('Байршил'), job.place),
                if (job != null && job.workloadLabel.isNotEmpty)
                  (tr('Ажлын төрөл'), job.workloadLabel),
                (tr('Илгээсэн'), Fmt.date(a.createdAt)),
              ]),
            ),
          ],
        ),
      ),
      _Section(
        title: tr('Анкетын мэдээлэл'),
        child: _Facts([
          (tr('Анкетын дугаар'), '№${a.id}'),
          (tr('Анкетын төлөв'), a.stageLabel),
          (tr('Сүүлд шинэчилсэн'), Fmt.date(a.updatedAt ?? a.createdAt)),
        ]),
      ),
      _Section(
        title: tr('Илгээсэн баримт бичиг'),
        child: _Documents(application: a, onOpen: (u) => _open(context, u)),
      ),
      _Section(
        title: tr('Анкетын явц'),
        child: _Progress(application: a),
      ),
      if (contact != null)
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
                children: [
                  Text(
                    tr('Тусламж хэрэгтэй юу?'),
                    style: AppTextStyles.body1Bold,
                  ),
                  Text(
                    tr('Анкеттай холбоотой асуултаа хүний нөөцөөс лавлаарай.'),
                    style: AppTextStyles.caption1.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              ArrowLinkButton(
                label: tr('Хүний нөөцтэй холбогдох'),
                outlined: false,
                onPressed: () => _open(context, contact),
              ),
            ],
          ),
        ),
    ];

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      children: [
        for (final (i, s) in sections.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          FadeSlideIn.staggered(index: i, child: s),
        ],
      ],
    );
  }
}

/// White, 24px-rounded block.
class _Card extends StatelessWidget {
  const _Card({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: AppColors.bgPrimary,
      borderRadius: BorderRadius.circular(AppRadius.xl),
    ),
    child: child,
  );
}

/// A [_Card] with a bold title and a divider under it.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => _Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Text(title, style: AppTextStyles.body1Bold),
        Divider(height: 1, color: AppColors.fgSecondaryHover),
        child,
      ],
    ),
  );
}

/// Grey labels on the left, values on the right.
class _Facts extends StatelessWidget {
  const _Facts(this.rows);

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) => Column(
    spacing: AppSpacing.sm,
    children: [
      for (final (label, value) in rows)
        Row(
          spacing: AppSpacing.md,
          children: [
            Text(
              label,
              style: AppTextStyles.caption1.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            // The value sits at the right edge, as in the design.
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: AppTextStyles.body2Medium,
              ),
            ),
          ],
        ),
    ],
  );
}

/// The CV file on the profile and the cover letter, if any.
class _Documents extends StatelessWidget {
  const _Documents({required this.application, required this.onOpen});

  final Application application;
  final ValueChanged<Uri> onOpen;

  void _showLetter(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.bgPrimary,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              Text(tr('Мотивацын захидал'), style: AppTextStyles.body1Bold),
              Text(application.coverLetter, style: AppTextStyles.body2),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resume = application.resumeUrl;
    final rows = <Widget>[
      if (resume != null)
        () {
          final name = Uri.decodeComponent(
            Uri.parse(resume).pathSegments.lastOrNull ?? 'CV',
          );
          final ext = name.contains('.') ? name.split('.').last : '';
          return _DocumentRow(
            name: name,
            caption: ext.isEmpty ? tr('CV файл') : '${ext.toUpperCase()} · CV',
            action: appSvg(AppAssets.downloadArrow, width: 24, height: 24),
            onTap: () => onOpen(Uri.parse(resume)),
          );
        }(),
      if (application.coverLetter.trim().isNotEmpty)
        _DocumentRow(
          name: tr('Мотивацын захидал'),
          caption: tr('Текст'),
          action: appSvg(AppAssets.arrowRightBrand, width: 24, height: 24),
          onTap: () => _showLetter(context),
        ),
    ];
    if (rows.isEmpty) {
      return Text(
        tr('Баримт бичиг хавсаргаагүй.'),
        style: AppTextStyles.caption1.copyWith(color: AppColors.textSecondary),
      );
    }
    return Column(
      spacing: AppSpacing.md,
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) Divider(height: 1, color: AppColors.fgSecondaryHover),
          row,
        ],
      ],
    );
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({
    required this.name,
    required this.caption,
    required this.action,
    required this.onTap,
  });

  final String name;
  final String caption;
  final Widget action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.md,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.actionBorderBrand,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: appSvg(AppAssets.fileText, width: 24, height: 24),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: AppTextStyles.body2Medium,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                caption,
                style: AppTextStyles.caption1.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Pressable(
          child: Material(
            color: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              side: BorderSide(color: AppColors.fgSecondaryHover),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: action,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The five steps with a check, a brand dot or a grey dot, joined by a line
/// that is green up to where the application is.
class _Progress extends StatelessWidget {
  const _Progress({required this.application});

  final Application application;

  @override
  Widget build(BuildContext context) {
    final steps = application.steps;
    return Column(
      children: [
        for (final (i, step) in steps.indexed)
          FadeSlideIn.staggered(
            index: i,
            base: Motion.medium,
            offset: const Offset(0, 8),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [
                  SizedBox(
                    width: 24,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      // The line runs on to the next mark's centre, under it.
                      clipBehavior: Clip.none,
                      children: [
                        if (i < steps.length - 1)
                          Positioned(
                            top: 12,
                            bottom: -12,
                            child: Container(
                              width: 1,
                              color: step.state == ProgressState.done
                                  ? AppColors.bgSuccessPrimary
                                  : AppColors.borderPrimary,
                            ),
                          ),
                        _StageMark(state: step.state),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: i < steps.length - 1 ? AppSpacing.lg : 0,
                      ),
                      child: _StageLabel(
                        step: step,
                        date: i == 0 ? application.createdAt : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _StageMark extends StatelessWidget {
  const _StageMark({required this.state});

  final ProgressState state;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 24,
      child: switch (state) {
        ProgressState.done => DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.bgSuccessPrimary,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: appSvg(AppAssets.checkSuccessMd, width: 16, height: 16),
          ),
        ),
        ProgressState.current => DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.actionBorderBrand,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: AppColors.strokePrimary,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
        ProgressState.waiting => Center(
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.borderPrimary,
              shape: BoxShape.circle,
            ),
          ),
        ),
      },
    );
  }
}

class _StageLabel extends StatelessWidget {
  const _StageLabel({required this.step, this.date});

  final ApplicationStep step;
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final current = step.state == ProgressState.current;
    final color = current ? AppColors.strokePrimary : null;
    final caption = switch (step.state) {
      ProgressState.done =>
        date == null ? step.caption : '${step.caption} · ${Fmt.date(date!)}',
      ProgressState.current => tr('Одоо энэ шатанд'),
      ProgressState.waiting => tr('Хүлээгдэж байна'),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                step.title,
                style: AppTextStyles.body2Medium.copyWith(color: color),
              ),
              Text(
                caption,
                style: AppTextStyles.caption1.copyWith(
                  color: color ?? AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (current)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.actionBorderBrand,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(
              tr('Явагдаж байна'),
              style: AppTextStyles.caption2Medium.copyWith(
                color: AppColors.bgContainer,
              ),
            ),
          ),
      ],
    );
  }
}
