import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/cv_analysis.dart';
import 'cv_cards.dart';
import '../../../../core/l10n/tr.dart';

BoxDecoration _brandBox() => BoxDecoration(
  color: AppColors.bgBrandSecondary,
  border: Border.all(color: AppColors.strokeSecondary),
  borderRadius: BorderRadius.circular(AppRadius.md),
);

/// "CV нийцлийн оноо" (the AI's score with its rationale), or, when the AI
/// analysis isn't available, the profile completeness clearly labelled as
/// such with the reason.
class CvScoreCard extends StatelessWidget {
  const CvScoreCard({super.key, required this.analysis});

  final CvAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final ai = analysis.isAi;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: _brandBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Text(
            ai ? tr('CV нийцлийн оноо') : tr('ПРОФАЙЛЫН ОНОО'),
            style: AppTextStyles.body1Medium.copyWith(
              color: AppColors.textBrandStrong,
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CountUp(
                value: ai ? analysis.score! : analysis.profileScore,
                style: AppTextStyles.display2.copyWith(
                  color: AppColors.textBrandHover,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text('/100', style: AppTextStyles.body1Medium),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                if (!ai)
                  Text(
                    tr(
                      'AI үнэлгээ биш: профайлын {0} хэсгээс {1} нь бөглөгдсөн.',
                      [analysis.profileTotal, analysis.profileComplete],
                    ),
                    style: AppTextStyles.caption1Medium,
                  ),
                Text(
                  analysis.summary,
                  style: ai
                      ? AppTextStyles.caption1Medium
                      : AppTextStyles.caption2.copyWith(
                          color: AppColors.textTertiary,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Strengths (check) and improvements (plus) as tip cards, like the Figma's
/// "AI ANALYSIS" frame, then what the AI read from the CV.
class CvAnalysisDetails extends StatelessWidget {
  const CvAnalysisDetails({super.key, required this.analysis});

  final CvAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    var i = 0;
    Widget stagger(Widget child) =>
        FadeSlideIn.staggered(index: ++i, child: child);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lgWide,
      children: [
        for (final s in analysis.strengths)
          stagger(
            CvTipCard(
              icon: AppAssets.checkBrandLg,
              iconBackground: AppColors.bgBrandSecondary,
              title: tr('Давуу тал'),
              caption: s,
              captionStyle: AppTextStyles.caption2,
            ),
          ),
        for (final s in analysis.improvements)
          stagger(
            CvTipCard(
              icon: AppAssets.plusWarning,
              iconBackground: AppColors.bgWarningPrimary,
              title: tr('Сайжруулах'),
              caption: s,
              captionStyle: AppTextStyles.caption2,
            ),
          ),
        if (analysis.skills.isNotEmpty ||
            analysis.experience.isNotEmpty ||
            analysis.education.isNotEmpty)
          stagger(_Detected(analysis: analysis)),
      ],
    );
  }
}

class _Detected extends StatelessWidget {
  const _Detected({required this.analysis});

  final CvAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    Widget section(String title, List<String> lines) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Text(title, style: AppTextStyles.caption1Bold),
        for (final line in lines)
          Text(
            line,
            style: AppTextStyles.caption2.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        border: Border.all(color: AppColors.fgDisabled),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Text(
            tr('CV-ээс танигдсан мэдээлэл'),
            style: AppTextStyles.body2Medium.copyWith(
              color: AppColors.textBrandHover,
            ),
          ),
          if (analysis.experience.isNotEmpty)
            section(tr('Ажлын туршлага'), analysis.experience),
          if (analysis.education.isNotEmpty)
            section(tr('Боловсрол'), analysis.education),
          if (analysis.skills.isNotEmpty)
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final s in analysis.skills)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgBrandSecondary,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(
                      s,
                      style: AppTextStyles.caption2Medium.copyWith(
                        color: AppColors.textBrandHover,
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

/// Profile fields read from the CV, each with a checkbox; nothing is saved
/// until the seeker confirms.
class CvSuggestionsCard extends StatefulWidget {
  const CvSuggestionsCard({
    super.key,
    required this.suggestions,
    required this.applying,
    required this.onApply,
  });

  /// Only the ones not applied yet.
  final List<CvSuggestion> suggestions;
  final bool applying;
  final ValueChanged<List<String>> onApply;

  @override
  State<CvSuggestionsCard> createState() => _CvSuggestionsCardState();
}

class _CvSuggestionsCardState extends State<CvSuggestionsCard> {
  late Set<String> _picked = {for (final s in widget.suggestions) s.key};

  @override
  void didUpdateWidget(CvSuggestionsCard old) {
    super.didUpdateWidget(old);
    final keys = {for (final s in widget.suggestions) s.key};
    _picked = _picked.intersection(keys);
  }

  @override
  Widget build(BuildContext context) {
    // A Material, not a decorated box, so the checkbox tiles' ink shows.
    return Material(
      color: AppColors.bgBrandSecondary,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: AppColors.strokeSecondary),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            Text(
              tr('Профайлд нэмэх санал'),
              style: AppTextStyles.body1Medium.copyWith(
                color: AppColors.textBrandStrong,
              ),
            ),
            Text(
              tr(
                'AI таны CV-ээс уншсан мэдээллийг профайлд нэмэх боломжтой. Сонгосон зүйлс л хадгалагдана.',
              ),
              style: AppTextStyles.caption2.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
            for (final s in widget.suggestions)
              CheckboxListTile(
                key: ValueKey('suggestion-${s.key}'),
                value: _picked.contains(s.key),
                onChanged: widget.applying
                    ? null
                    : (on) => setState(
                        () => on == true
                            ? _picked.add(s.key)
                            : _picked.remove(s.key),
                      ),
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.btnPrimary,
                title: Text(s.label, style: AppTextStyles.caption1Bold),
                subtitle: Text(
                  s.display,
                  style: AppTextStyles.caption2,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            AppButton(
              label: tr('Сонгосныг профайлд хадгалах'),
              loading: widget.applying,
              onPressed: _picked.isEmpty || widget.applying
                  ? null
                  : () => widget.onApply([
                      for (final s in widget.suggestions)
                        if (_picked.contains(s.key)) s.key,
                    ]),
            ),
          ],
        ),
      ),
    );
  }
}

/// "AI ANALYSIS": shown while the AI reads the CV (up to ~25 s, more when
/// the server is waking up), with the steps it goes through.
class CvAnalyzingCard extends StatefulWidget {
  const CvAnalyzingCard({super.key});

  @override
  State<CvAnalyzingCard> createState() => _CvAnalyzingCardState();
}

class _CvAnalyzingCardState extends State<CvAnalyzingCard> {
  static const _steps = [
    'CV файлаас текст уншиж байна…',
    'Ур чадвар, туршлагыг таньж байна…',
    'Бүтэц, агуулгыг үнэлж байна…',
    'Сайжруулах зөвлөмж бэлдэж байна…',
  ];

  int _step = 0;
  late final Timer _timer = Timer.periodic(
    const Duration(seconds: 4),
    (_) => setState(() => _step = (_step + 1) % _steps.length),
  );

  @override
  void initState() {
    super.initState();
    _timer; // start
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgBrandSecondary,
        border: Border.all(color: AppColors.fgDisabled, width: 2),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              appSvg(AppAssets.sparkleBrandSm, width: 20, height: 20),
              Text(
                tr('AI таны CV-г шинжилж байна'),
                style: AppTextStyles.caption1Bold.copyWith(
                  color: AppColors.textBrandHover,
                ),
              ),
            ],
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: LinearProgressIndicator(
              minHeight: 6,
              color: AppColors.btnPrimary,
              backgroundColor: AppColors.fgDisabled,
            ),
          ),
          FadeSwitcher(
            child: Text(
              tr(_steps[_step]),
              key: ValueKey(_step),
              style: AppTextStyles.caption2Medium,
            ),
          ),
          Text(
            tr('Энэ нь 30 секунд орчим үргэлжилж магадгүй.'),
            style: AppTextStyles.caption2.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
