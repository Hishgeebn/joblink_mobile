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
import '../../../../core/utils/formatters.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/feedback_card.dart';
import '../../../../shared/widgets/job_listing_card.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../../cv/domain/cv_data.dart';
import '../../../cv/presentation/cubit/cv_cubits.dart';
import '../../data/jobs_repository.dart';
import '../../domain/job.dart';
import '../../../../shared/widgets/radio_dot.dart';
import '../../../../core/l10n/tr.dart';

class _ApplyCubit extends SubmitCubit<void> {
  Future<void> apply(int jobId) =>
      run(() => getIt<JobsRepository>().apply(jobId));
}

/// "CV сонгох" then "Хүсэлтээ баталгаажуулах". Pops true once applied.
class ApplyPage extends StatefulWidget {
  const ApplyPage({super.key, required this.job});

  final Job job;

  @override
  State<ApplyPage> createState() => _ApplyPageState();
}

class _ApplyPageState extends State<ApplyPage> {
  bool _confirming = false;

  void _back() => setState(() => _confirming = false);

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => CvDataCubit(getIt())..load()),
        BlocProvider(create: (_) => _ApplyCubit()),
      ],
      child: BlocListener<_ApplyCubit, SubmitState<void>>(
        listener: (context, state) async {
          if (state.status == SubmitStatus.failure) {
            context.showMessage(state.error!);
          }
          if (state.status == SubmitStatus.success) {
            await showFeedbackDialog(
              context,
              title: tr('Хүсэлт амжилттай илгээгдлээ!'),
              caption: tr('Таны CV {0}-д амжилттай хүргэгдлээ.', [
                job.company.name,
              ]),
              buttonLabel: tr('Дуусгах'),
            );
            if (context.mounted) context.pop(true);
          }
        },
        // The system back steps out of the confirmation first, like the
        // bar's arrow does.
        child: PopScope(
          canPop: !_confirming,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _back();
          },
          child: Scaffold(
            body: Column(
              children: [
                AppBackBar(
                  title: _confirming
                      ? tr('Хүсэлтээ баталгаажуулах')
                      : tr('CV сонгох'),
                  onBack: _confirming ? _back : null,
                ),
                Expanded(
                  child: BlocBuilder<CvDataCubit, SubmitState<CvData>>(
                    builder: (context, cv) => FadeSwitcher(
                      child: KeyedSubtree(
                        key: ValueKey(_confirming),
                        child: _step(context, job, cv),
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

  /// "CV сонгох" or, once continued, "Хүсэлтээ баталгаажуулах".
  Widget _step(BuildContext context, Job job, SubmitState<CvData> cv) {
    final confirming = _confirming;
    final note = Text(
      confirming
          ? tr(
              'Таны CV болон хүсэлт ажил олгогчид илгээгдэнэ. Илгээсний дараа хүсэлтийн явцыг хянах боломжтой.',
            )
          : tr('Та сонгосон CV-гээ ажил олгогчид илгээнэ.'),
      style: AppTextStyles.caption2,
      textAlign: TextAlign.center,
    );
    final button = BlocBuilder<_ApplyCubit, SubmitState<void>>(
      builder: (context, state) => AppButton(
        label: confirming ? tr('Баталгаажуулах') : tr('Үргэлжлүүлэх'),
        loading: state.isLoading,
        onPressed: cv.data == null
            ? null
            : () => confirming
                  ? context.read<_ApplyCubit>().apply(job.id)
                  : setState(() => _confirming = true),
      ),
    );
    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      children: [
        Text(
          confirming ? job.title : tr('Ямар CV илгээх вэ?'),
          style: confirming ? AppTextStyles.body1Bold : AppTextStyles.body2Bold,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          confirming ? job.company.name : '${job.company.name} · ${job.title}',
          style: AppTextStyles.caption2,
        ),
        const SizedBox(height: AppSpacing.md),
        FadeSlideIn(
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.bgPrimary,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.lgWide,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        confirming ? tr('ИЛГЭЭХ CV') : tr('Миний CV-үүд'),
                        style: AppTextStyles.body1Bold.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                    if (!confirming)
                      Pressable(
                        onTap: () async {
                          final data = context.read<CvDataCubit>();
                          await context.push(Routes.cv);
                          // The CV may have changed there.
                          if (!data.isClosed) data.load();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          child: Text(
                            tr('+ Шинэ CV үүсгэх'),
                            style: AppTextStyles.caption2Bold.copyWith(
                              color: AppColors.textBrandHover,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                FadeSwitcher(
                  child: cv.data != null
                      ? Pressable(
                          key: const ValueKey('cv'),
                          child: _CvOption(data: cv.data!),
                        )
                      : cv.status == SubmitStatus.failure
                      ? EmptyState(
                          key: const ValueKey('error'),
                          message: cv.error!,
                          onRetry: context.read<CvDataCubit>().load,
                        )
                      : const Padding(
                          key: ValueKey('loading'),
                          padding: EdgeInsets.all(AppSpacing.lg),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.sm,
                  children: confirming ? [note, button] : [button, note],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The profile CV: what every application sends (with any uploaded file).
class _CvOption extends StatelessWidget {
  const _CvOption({required this.data});

  final CvData data;

  @override
  Widget build(BuildContext context) {
    final details = [
      if (data.headline.isNotEmpty) data.headline,
      if (data.updatedAt != null)
        tr('Шинэчилсэн: {0}', [Fmt.date(data.updatedAt!)]),
      if (data.resumeUrl != null) tr('файл хавсаргасан'),
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        border: Border.all(color: AppColors.bgContainer),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Row(
            spacing: AppSpacing.md,
            children: [
              appSvg(AppAssets.cvDocument, width: 24, height: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.sm,
                  children: [
                    Text(
                      tr('Миний CV'),
                      style: AppTextStyles.body2Bold.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                    if (details.isNotEmpty)
                      Text(
                        details,
                        style: AppTextStyles.caption1Medium.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(10),
                child: RadioDot(selected: true),
              ),
            ],
          ),
          Text(
            tr('Одоогийн сонголт'),
            style: AppTextStyles.caption2Bold.copyWith(
              color: AppColors.textBrand,
            ),
          ),
        ],
      ),
    );
  }
}
