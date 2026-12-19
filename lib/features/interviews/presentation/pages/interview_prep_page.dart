import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/snackbars.dart';

/// The practice interview kinds the design offers.
enum PracticeKind {
  hr('HR ярилцлага', 'Өөрийгөө танилцуулах, зан төлөв, туршлага.'),
  professional(
    'Мэргэжлийн ярилцлага',
    'Мэргэжлийн мэдлэг, ур чадвар, ажлын туршлага.',
  ),
  full(
    'Бүрэн хэмжээний ярилцлага',
    'HR болон мэргэжлийн асуултыг хослуулсан симуляци.',
  );

  const PracticeKind(this.title, this.caption);
  final String title;
  final String caption;
}

/// "AI ярилцлагын бэлтгэл": pick a kind of practice interview.
///
/// The practice itself (AI questions and feedback) needs an API the backend
/// doesn't have yet, so starting says it is coming.
class InterviewPrepPage extends StatefulWidget {
  const InterviewPrepPage({super.key});

  @override
  State<InterviewPrepPage> createState() => _InterviewPrepPageState();
}

class _InterviewPrepPageState extends State<InterviewPrepPage> {
  PracticeKind? _kind;

  void _start() => context.showMessage(
    _kind == null
        ? 'Ярилцлагын төрлөө сонгоно уу.'
        : 'AI ярилцлагын дасгал удахгүй нээгдэнэ.',
  );

  @override
  Widget build(BuildContext context) {
    final onCoach = AppColors.isDark ? Colors.white : const Color(0xFF171717);
    final divider = Divider(height: 1, color: AppColors.borderPrimary);
    return Scaffold(
      body: Column(
        children: [
          const AppBackBar(title: 'AI ярилцлагын бэлтгэл'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              children: [
                FadeSlideIn(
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
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 10,
                      children: [
                        Text(
                          'Ярилцлагадаа амжилттай бэлдээрэй.',
                          style: AppTextStyles.body1Bold,
                        ),
                        Text(
                          'AI туслахтай бодит ярилцлага хийж, өөртөө итгэлтэй болоорой.',
                          style: AppTextStyles.caption2.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                        divider,
                        Container(
                          constraints: const BoxConstraints(minHeight: 110),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.lg,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.strokeSecondary,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: AppSpacing.sm,
                            children: [
                              Text(
                                'AI Interview Coach',
                                style: AppTextStyles.caption1Bold.copyWith(
                                  color: onCoach,
                                ),
                              ),
                              Text(
                                'Таны сонгосон ажлын байрны шаардлагад тохируулан ярилцлагыг бэлтгэнэ.',
                                style: AppTextStyles.caption2.copyWith(
                                  color: onCoach,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.btnPrimary,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.sm,
                                  ),
                                ),
                                child: Text(
                                  'AI Powered',
                                  style: AppTextStyles.caption2Medium.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        divider,
                        Text(
                          'Ярилцлагын төрлөө сонгоно уу',
                          style: AppTextStyles.body2Bold,
                        ),
                        for (final (i, kind) in PracticeKind.values.indexed)
                          FadeSlideIn.staggered(
                            index: i + 1,
                            child: Padding(
                              padding: EdgeInsets.only(
                                bottom: i < PracticeKind.values.length - 1
                                    ? 2
                                    : 0,
                              ),
                              child: _KindCard(
                                kind: kind,
                                selected: _kind == kind,
                                onTap: () => setState(() => _kind = kind),
                              ),
                            ),
                          ),
                        AppButton(
                          label: 'Ярилцлага Эхлүүлэх',
                          bold: true,
                          trailingIcon: AppAssets.arrowRightWhite,
                          onPressed: _start,
                        ),
                      ],
                    ),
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

/// A kind of practice: title, caption and an arrow ("option of cv result").
class _KindCard extends StatelessWidget {
  const _KindCard({
    required this.kind,
    required this.selected,
    required this.onTap,
  });

  final PracticeKind kind;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.lg);
    return Pressable(
      child: AnimatedContainer(
        duration: Motion.reduced(context) ? Duration.zero : Motion.fast,
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: selected ? AppColors.strokePrimary : AppColors.borderPrimary,
          ),
        ),
        child: Material(
          color: AppColors.bgPrimary,
          borderRadius: radius,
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
                          kind.title,
                          style: AppTextStyles.body2Bold.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                        Text(
                          kind.caption,
                          style: AppTextStyles.caption1Medium.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: appSvg(
                      AppAssets.arrowRightGrey,
                      width: 20,
                      height: 20,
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
