import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/feedback_card.dart';
import '../../../../shared/widgets/job_listing_card.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../domain/interview.dart';
import '../cubit/interview_cubits.dart';
import '../widgets/interview_tag.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/l10n/tr.dart';
import '../../../../core/l10n/app_language.dart';

/// "Урилгын дэлгэрэнгүй": when and where, and the applicant's answer.
class InvitationDetailPage extends StatelessWidget {
  const InvitationDetailPage({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          // A new language: a new cubit, so the content loads again, translated.
          key: ValueKey(AppLanguage.current),
          create: (_) => InterviewDetailCubit(getIt(), id)..load(),
        ),
        BlocProvider(create: (_) => InterviewAnswerCubit(getIt())),
      ],
      child: Scaffold(
        body: Column(
          children: [
            AppBackBar(title: tr('Урилгын дэлгэрэнгүй')),
            Expanded(
              child: BlocBuilder<InterviewDetailCubit, SubmitState<Interview>>(
                builder: (context, state) {
                  final i = state.data;
                  return FadeSwitcher(
                    child: state.status == SubmitStatus.failure
                        ? EmptyState(
                            key: const ValueKey('error'),
                            message: state.error!,
                            onRetry: context.read<InterviewDetailCubit>().load,
                          )
                        : i == null
                        ? const Center(
                            key: ValueKey('loading'),
                            child: CircularProgressIndicator(),
                          )
                        : SingleChildScrollView(
                            key: const ValueKey('content'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.md,
                            ),
                            child: FadeSlideIn(child: _Details(interview: i)),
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

class _Details extends StatefulWidget {
  const _Details({required this.interview});

  final Interview interview;

  @override
  State<_Details> createState() => _DetailsState();
}

class _DetailsState extends State<_Details> {
  late InterviewAnswer? _choice = widget.interview.answer;
  late final _note = TextEditingController(text: widget.interview.note);

  static const _options = [
    (
      InterviewAnswer.accepted,
      'Оролцох боломжтой',
      'Товлосон цагт ярилцлагад оролцоно.',
    ),
    (
      InterviewAnswer.reschedule,
      'Өөр цаг товлох хүсэлт илгээх',
      'Товлосон цаг тохиромжгүй бол өөр цаг санал болгоно.',
    ),
    (
      InterviewAnswer.declined,
      'Оролцох боломжгүй',
      'Энэ ярилцлагын урилгаас татгалзана.',
    ),
  ];

  static const _done = {
    InterviewAnswer.accepted: 'Урилгыг зөвшөөрлөө',
    InterviewAnswer.reschedule: 'Хүсэлт илгээгдлээ',
    InterviewAnswer.declined: 'Урилгаас татгалзлаа',
  };

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _send() {
    final choice = _choice;
    if (choice == null) {
      context.showMessage(tr('Хариугаа сонгоно уу.'));
      return;
    }
    if (choice == InterviewAnswer.reschedule && _note.text.trim().isEmpty) {
      context.showMessage(tr('Танд тохирох өдөр, цагаа бичнэ үү.'));
      return;
    }
    context.read<InterviewAnswerCubit>().send(
      widget.interview.id,
      choice,
      _note.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final i = widget.interview;
    final place = i.location.isNotEmpty
        ? i.location
        : (modeLabels[i.mode] ?? '');
    return BlocListener<InterviewAnswerCubit, SubmitState<Interview>>(
      listener: (context, state) async {
        if (state.status == SubmitStatus.failure) {
          context.showMessage(state.error!);
        }
        if (state.status == SubmitStatus.success) {
          await showFeedbackDialog(
            context,
            title: tr(_done[state.data!.answer]!),
            caption: tr('Таны хариуг ажил олгогчид илгээлээ.'),
            buttonLabel: tr('Дуусгах'),
          );
          if (context.mounted) context.pop();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          color: AppColors.bgPrimary,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            InterviewTag(interview: i),
            Text(i.jobTitle, style: AppTextStyles.caption1Medium),
            Text(
              i.company.name,
              style: AppTextStyles.caption2.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            if (i.job case final job?) ...[
              JobMeta([
                (AppAssets.pinSm, job.place),
                (AppAssets.suitcaseCheckSm, job.workloadLabel),
              ]),
              if (job.salary.isNotEmpty)
                Text(job.salary, style: AppTextStyles.caption1Bold),
            ],
            Divider(height: 1, color: AppColors.borderPrimary),
            _Fact(
              icon: AppAssets.calendar,
              title: tr('Ярилцлагын огноо'),
              value:
                  '${Fmt.date(i.scheduledAt)} · ${Fmt.weekday(i.scheduledAt)}',
            ),
            _Fact(
              icon: AppAssets.clock,
              title: tr('Цаг'),
              value: tr('{0} ({1} минут)', [
                Fmt.time(i.scheduledAt),
                i.duration,
              ]),
            ),
            _Fact(
              icon: AppAssets.pin,
              title: i.mode == 'online' ? tr('Холбоос') : tr('Байршил'),
              value: place,
            ),
            Divider(height: 1, color: AppColors.borderPrimary),
            if (i.canAnswer) ...[
              Text(tr('Таны хариу'), style: AppTextStyles.caption1Bold),
              for (final (n, (answer, title, caption)) in _options.indexed)
                FadeSlideIn.staggered(
                  index: n,
                  base: Motion.fast,
                  offset: const Offset(0, 10),
                  child: _Option(
                    title: tr(title),
                    caption: tr(caption),
                    selected: _choice == answer,
                    // Not while the answer is on its way.
                    onTap:
                        context.select(
                          (InterviewAnswerCubit c) => c.state.isLoading,
                        )
                        ? null
                        : () => setState(() => _choice = answer),
                  ),
                ),
              AnimatedSize(
                duration: Motion.reduced(context)
                    ? Duration.zero
                    : Motion.medium,
                curve: Motion.enter,
                alignment: Alignment.topCenter,
                child: _choice != InterviewAnswer.reschedule
                    ? const SizedBox(width: double.infinity)
                    : TextField(
                        controller: _note,
                        // "Write a time" is stale once they type, and it
                        // sits over the send button.
                        onChanged: (_) =>
                            ScaffoldMessenger.of(context)
                                .removeCurrentSnackBar(),
                        minLines: 2,
                        maxLines: 4,
                        maxLength: 500,
                        style: AppTextStyles.body2.copyWith(
                          color: AppColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: tr(
                            'Жишээ: Пүрэв гарагт 14:00-өөс хойш боломжтой',
                          ),
                          hintStyle: AppTextStyles.body2.copyWith(
                            color: AppColors.textTertiary,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                      ),
              ),
              BlocBuilder<InterviewAnswerCubit, SubmitState<Interview>>(
                builder: (context, state) => AppButton(
                  label: tr('Хүсэлт илгээх'),
                  bold: true,
                  loading: state.isLoading,
                  onPressed: _send,
                ),
              ),
            ] else
              Text(
                i.isScheduled
                    ? tr('Ярилцлагын цаг өнгөрсөн тул хариу өгөх боломжгүй.')
                    : tr('Энэ ярилцлагад хариу өгөх шаардлагагүй.'),
                style: AppTextStyles.caption1.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.title, required this.value});

  final String icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.sm,
      children: [
        Padding(
          padding: const EdgeInsets.all(10),
          child: appSvg(icon, width: 24, height: 24),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.body2Bold),
              Text(
                value,
                style: AppTextStyles.caption2.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// An answer card with a radio ("option of cv result").
class _Option extends StatelessWidget {
  const _Option({
    required this.title,
    required this.caption,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String caption;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final duration = Motion.reduced(context) ? Duration.zero : Motion.fast;
    return Pressable(
      enabled: onTap != null,
      child: AnimatedContainer(
        duration: duration,
        decoration: BoxDecoration(
          color: AppColors.bgPrimary,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        // Drawn on top so the border takes no room, as in the design.
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: selected ? AppColors.strokePrimary : AppColors.borderPrimary,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.lg,
              ),
              child: Row(
                spacing: AppSpacing.md,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.sm,
                      children: [
                        Text(
                          title,
                          style: AppTextStyles.body2Bold.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                        Text(
                          caption,
                          style: AppTextStyles.caption1Medium.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: AnimatedSwitcher(
                      duration: duration,
                      transitionBuilder: (child, a) =>
                          ScaleTransition(scale: a, child: child),
                      child: selected
                          ? KeyedSubtree(
                              key: const ValueKey(true),
                              child: appSvg(
                                AppAssets.radioChecked,
                                width: 20,
                                height: 20,
                              ),
                            )
                          : Container(
                              key: const ValueKey(false),
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: AppColors.bgPrimary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.borderPrimary,
                                  width: 1.5,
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
      ),
    );
  }
}
