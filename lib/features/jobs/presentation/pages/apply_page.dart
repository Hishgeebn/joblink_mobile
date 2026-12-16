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
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/feedback_card.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../../cv/domain/cv_data.dart';
import '../../../cv/presentation/cubit/cv_cubits.dart';
import '../../../profile/presentation/widgets/settings_widgets.dart';
import '../../data/jobs_repository.dart';
import '../../domain/job.dart';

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
              title: 'CV амжилттай илгээгдлээ!',
              caption: 'Хүсэлтийн явцаа "CV явц хянах" хэсгээс харна уу.',
              buttonLabel: 'Дуусгах',
            );
            if (context.mounted) context.pop(true);
          }
        },
        child: Scaffold(
          body: Column(
            children: [
              AppBackBar(
                title: _confirming ? 'Хүсэлтээ баталгаажуулах' : 'CV сонгох',
                onBack: _confirming
                    ? () => setState(() => _confirming = false)
                    : null,
              ),
              Expanded(
                child: BlocBuilder<CvDataCubit, SubmitState<CvData>>(
                  builder: (context, cv) => ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    children: [
                      Text(
                        _confirming ? job.title : 'Ямар CV илгээх вэ?',
                        style: AppTextStyles.body2Bold,
                      ),
                      Text(
                        _confirming
                            ? job.company.name
                            : '${job.company.name} · ${job.title}',
                        style: AppTextStyles.caption2,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.bgPrimary,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.md,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _confirming ? 'ИЛГЭЭХ CV' : 'Миний CV-ууд',
                                    style: AppTextStyles.body2Bold,
                                  ),
                                ),
                                if (!_confirming)
                                  GestureDetector(
                                    onTap: () => context.push(Routes.cv),
                                    child: Text(
                                      '+ Шинэ CV үүсгэх',
                                      style: AppTextStyles.caption2Bold
                                          .copyWith(color: AppColors.textBrand),
                                    ),
                                  ),
                              ],
                            ),
                            if (cv.data == null)
                              const Padding(
                                padding: EdgeInsets.all(AppSpacing.lg),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else
                              _CvOption(data: cv.data!),
                            if (_confirming)
                              Text(
                                'Таны CV болон хүсэлт ажил олгогчид илгээгдэнэ. Илгээсний дараа хүсэлтийн явцыг хянах боломжтой.',
                                style: AppTextStyles.caption2,
                                textAlign: TextAlign.center,
                              ),
                            BlocBuilder<_ApplyCubit, SubmitState<void>>(
                              builder: (context, state) => AppButton(
                                label: _confirming
                                    ? 'Баталгаажуулах'
                                    : 'Үргэлжлүүлэх',
                                loading: state.isLoading,
                                onPressed: cv.data == null
                                    ? null
                                    : () => _confirming
                                          ? context.read<_ApplyCubit>().apply(
                                              job.id,
                                            )
                                          : setState(() => _confirming = true),
                              ),
                            ),
                            if (!_confirming)
                              Text(
                                'Та сонгосон CV-гээ ажил олгогчид илгээнэ.',
                                style: AppTextStyles.caption2,
                                textAlign: TextAlign.center,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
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
      if (data.updatedAt != null) 'Шинэчилсэн: ${Fmt.date(data.updatedAt!)}',
      if (data.resumeUrl != null) 'файл хавсаргасан',
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.bgContainer),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.bgBrandPrimary,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: appSvg(AppAssets.cvDocument, width: 20, height: 20),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                Text('Миний CV', style: AppTextStyles.body2Bold),
                if (details.isNotEmpty)
                  Text(details, style: AppTextStyles.caption2),
                Text(
                  'Одоогийн сонголт',
                  style: AppTextStyles.caption2Bold.copyWith(
                    color: AppColors.textBrand,
                  ),
                ),
              ],
            ),
          ),
          const RadioDot(selected: true),
        ],
      ),
    );
  }
}
