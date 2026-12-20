import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/motion/motion.dart';

import '../../../../app/routes.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../domain/cv_analysis.dart';
import '../../domain/cv_data.dart';
import '../cubit/cv_cubits.dart';
import '../widgets/cv_analysis_widgets.dart';
import '../widgets/cv_cards.dart';
import '../widgets/cv_preview_card.dart';
import '../widgets/cv_progress_header.dart';
import '../../../../core/l10n/tr.dart';

/// The CV preview and its analysis, before confirming it: the AI's score,
/// strengths, improvements and suggested profile fields when the uploaded
/// file was analysed, else the profile completeness check.
class CvResultPage extends StatelessWidget {
  const CvResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CvResultCubit(getIt())..load(),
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
  bool _tabPicked = false;

  void _rerun(BuildContext context, CvResultState state) {
    if (state.data?.resumeUrl == null) {
      context.showMessage(
        tr('AI шинжилгээ хийхийн тулд эхлээд CV файлаа оруулна уу.'),
      );
      context.pushReplacement(Routes.cvUpload);
      return;
    }
    setState(() => _tab = 1);
    context.read<CvResultCubit>().analyze();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBackBar(title: tr('Үр дүн харах')),
          Expanded(
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.lgWide,
                ),
                child: BlocConsumer<CvResultCubit, CvResultState>(
                  listener: (context, state) {
                    if (state.message != null) {
                      context.showMessage(state.message!);
                    }
                    // Open on the analysis when there is a real one.
                    if (!_tabPicked && !state.loading) {
                      _tabPicked = true;
                      if (state.analysis?.isAi == true) {
                        setState(() => _tab = 1);
                      }
                    }
                  },
                  builder: (context, state) {
                    final data = state.data;
                    final analysis = state.analysis;
                    return Column(
                      spacing: AppSpacing.lgWide,
                      children: [
                        const CvProgressHeader(step: 3),
                        _Segmented(
                          labels: [
                            tr('Урьдчилж харах'),
                            analysis?.isAi == true
                                ? tr('AI дүн шинжилгээ')
                                : tr('Дүн шинжилгээ'),
                          ],
                          selected: _tab,
                          onChanged: (i) => setState(() => _tab = i),
                        ),
                        Expanded(
                          child: FadeSwitcher(
                            child: switch (state) {
                              CvResultState(error: final error?) => _Retry(
                                key: const ValueKey('error'),
                                message: error,
                                onRetry: context.read<CvResultCubit>().load,
                              ),
                              _ when data == null => const Center(
                                key: ValueKey('loading'),
                                child: CircularProgressIndicator(),
                              ),
                              _ when _tab == 1 && state.analyzing =>
                                const SingleChildScrollView(
                                  key: ValueKey('analyzing'),
                                  child: CvAnalyzingCard(),
                                ),
                              _ => SingleChildScrollView(
                                key: ValueKey(_tab),
                                child: _tab == 0
                                    ? FadeSlideIn(
                                        scale: 0.98,
                                        child: CvPreviewCard(data: data),
                                      )
                                    : analysis == null
                                    ? _Analysis(data: data)
                                    : _AiAnalysis(
                                        analysis: analysis,
                                        applying: state.applying,
                                      ),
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
                                    label: tr('засах'),
                                    onTap: () =>
                                        context.pushReplacement(Routes.cvChat),
                                  ),
                                ),
                                Expanded(
                                  child: CvIconButton(
                                    icon: AppAssets.resetCircle,
                                    label: state.analyzing
                                        ? tr('Шинжилж байна…')
                                        : tr('AI шинэчлэх'),
                                    onTap: () {
                                      if (!state.analyzing && data != null) {
                                        _rerun(context, state);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            AppButton(
                              label: tr('CV батлах'),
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

/// The AI's analysis ("AI ANALYSIS" frame): score card, strengths and
/// improvements, what it read, and the suggested profile fields. When the
/// AI wasn't available, the profile completeness with the reason instead.
class _AiAnalysis extends StatelessWidget {
  const _AiAnalysis({required this.analysis, required this.applying});

  final CvAnalysis analysis;
  final bool applying;

  @override
  Widget build(BuildContext context) {
    if (!analysis.isAi) {
      // No AI score: the labelled profile score with the reason, then the
      // section checklist (the same tips the API sends as improvements).
      return _Analysis(
        data: context.read<CvResultCubit>().state.data!,
        header: CvScoreCard(analysis: analysis),
      );
    }
    final pending = analysis.pendingSuggestions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lgWide,
      children: [
        FadeSlideIn(child: CvScoreCard(analysis: analysis)),
        CvAnalysisDetails(analysis: analysis),
        if (pending.isNotEmpty)
          FadeSlideIn(
            child: CvSuggestionsCard(
              suggestions: pending,
              applying: applying,
              onApply: context.read<CvResultCubit>().apply,
            ),
          ),
      ],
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
  const _Analysis({required this.data, this.header});

  final CvData data;

  /// Replaces the profile score card (with the failed analysis' note).
  final Widget? header;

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
          child:
              header ??
              Container(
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
                      tr('ПРОФАЙЛЫН ОНОО'),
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
                        tr('Таны CV-ийн {0} хэсгээс {1} нь бүрэн байна.', [
                          CvSection.values.length,
                          data.completeCount,
                        ]),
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
                  : tr(_tips[section]!.$1),
              caption: data.isComplete(section)
                  ? tr('Бөглөгдсөн.')
                  : tr(_tips[section]!.$2),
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
          TextButton(onPressed: onRetry, child: Text(tr('Дахин оролдох'))),
        ],
      ),
    );
  }
}
