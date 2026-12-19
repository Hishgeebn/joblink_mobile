import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/motion/motion.dart';

import '../../../../app/routes.dart';
import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../domain/cv_data.dart';
import '../cubit/cv_cubits.dart';
import '../widgets/cv_cards.dart';
import '../widgets/cv_preview_card.dart';
import '../widgets/cv_progress_header.dart';

/// The CV preview and its completeness check, before confirming it.
class CvResultPage extends StatelessWidget {
  const CvResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CvDataCubit(getIt())..load(),
      child: const _CvResultView(),
    );
  }
}

class _CvResultView extends StatefulWidget {
  const _CvResultView();

  @override
  State<_CvResultView> createState() => _CvResultViewState();
}

class _CvResultViewState extends State<_CvResultView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const AppBackBar(title: 'Үр дүн'),
          Expanded(
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.lgWide,
                ),
                child: BlocBuilder<CvDataCubit, SubmitState<CvData>>(
                  builder: (context, state) {
                    final data = state.data;
                    return Column(
                      spacing: AppSpacing.lgWide,
                      children: [
                        const CvProgressHeader(step: 3),
                        _Segmented(
                          labels: const ['Урьдчилж харах', 'Дүн шинжилгээ'],
                          selected: _tab,
                          onChanged: (i) => setState(() => _tab = i),
                        ),
                        Expanded(
                          child: FadeSwitcher(
                            child: switch (state.status) {
                              SubmitStatus.failure => _Retry(
                                key: const ValueKey('error'),
                                message: state.error!,
                                onRetry: context.read<CvDataCubit>().load,
                              ),
                              _ when data == null => const Center(
                                key: ValueKey('loading'),
                                child: CircularProgressIndicator(),
                              ),
                              _ => SingleChildScrollView(
                                key: ValueKey(_tab),
                                child: _tab == 0
                                    ? FadeSlideIn(
                                        scale: 0.98,
                                        child: CvPreviewCard(data: data),
                                      )
                                    : _Analysis(data: data),
                              ),
                            },
                          ),
                        ),
                        Column(
                          spacing: 13,
                          children: [
                            Row(
                              spacing: 3,
                              children: [
                                Expanded(
                                  child: CvIconButton(
                                    icon: AppAssets.userEdit,
                                    label: 'засах',
                                    onTap: () =>
                                        context.pushReplacement(Routes.cvChat),
                                  ),
                                ),
                                Expanded(
                                  child: CvIconButton(
                                    icon: AppAssets.resetCircle,
                                    label: 'AI шинэчлэх',
                                    onTap: () => context.showMessage(
                                      'AI-аар сайжруулах боломж удахгүй нэмэгдэнэ.',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            AppButton(
                              label: 'CV батлах',
                              onPressed: data == null
                                  ? null
                                  : () =>
                                        context.pushReplacement(Routes.cvReady),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dark rounded track with the selected option on a light pill
/// ("Segmented Control").
class _Segmented extends StatelessWidget {
  const _Segmented({
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.bgContainer,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        spacing: AppSpacing.xs,
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == selected
                        ? AppColors.bgPrimary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: AppTextStyles.caption1.copyWith(
                      letterSpacing: 0,
                      color: i == selected
                          ? AppColors.textPrimary
                          : Colors.white,
                    ),
                    child: Text(labels[i]),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Profile score (sections filled, not an AI judgement) and a card per
/// section.
class _Analysis extends StatelessWidget {
  const _Analysis({required this.data});

  final CvData data;

  static const _tips = {
    CvSection.personal: (
      'Холбоо барих мэдээлэл',
      'Нэр, утас, байршлаа бүрэн оруулаарай.',
    ),
    CvSection.experience: (
      'Ажлын туршлага',
      'Ажилласан газар, албан тушаалаа нэмээрэй.',
    ),
    CvSection.education: ('Боловсрол', 'Төгссөн сургууль, мэргэжлээ нэмээрэй.'),
    CvSection.skills: (
      'Ур чадвар нэмэх',
      'Ур чадвар нэмбэл тохирох ажил олдох магадлал өснө.',
    ),
    CvSection.achievements: (
      'Амжилт, үр дүн',
      'Амжилтаа тоо баримттай тодорхойлж нэмээрэй.',
    ),
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.lgWide,
      children: [
        FadeSlideIn(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.bgBrandSecondary,
              border: Border.all(color: AppColors.strokeSecondary),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [
                Text(
                  'ПРОФАЙЛЫН ОНОО',
                  style: AppTextStyles.body1Medium.copyWith(
                    color: AppColors.textBrandStrong,
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    CountUp(
                      value: data.score,
                      style: AppTextStyles.display2.copyWith(
                        color: AppColors.textBrandHover,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Text('/100', style: AppTextStyles.body1Medium),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    'Таны CV-ийн ${CvSection.values.length} хэсгээс ${data.completeCount} нь бүрэн байна.',
                    style: AppTextStyles.caption1Medium,
                  ),
                ),
              ],
            ),
          ),
        ),
        for (final (i, section) in CvSection.values.indexed)
          FadeSlideIn.staggered(
            index: i + 1,
            child: CvTipCard(
              icon: data.isComplete(section)
                  ? AppAssets.checkBrandLg
                  : AppAssets.plusWarning,
              iconBackground: data.isComplete(section)
                  ? AppColors.bgBrandSecondary
                  : AppColors.bgWarningPrimary,
              title: data.isComplete(section)
                  ? section.label
                  : _tips[section]!.$1,
              caption: data.isComplete(section)
                  ? 'Бөглөгдсөн.'
                  : _tips[section]!.$2,
              captionStyle: AppTextStyles.caption2,
            ),
          ),
      ],
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: [
          Text(
            message,
            style: AppTextStyles.body2,
            textAlign: TextAlign.center,
          ),
          TextButton(onPressed: onRetry, child: const Text('Дахин оролдох')),
        ],
      ),
    );
  }
}
