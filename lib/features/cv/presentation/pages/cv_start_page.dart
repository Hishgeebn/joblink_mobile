import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/motion/motion.dart';

import '../../../../app/routes.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../widgets/cv_cards.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/l10n/tr.dart';

/// "Таны дараагийн боломж эндээс.": build a CV in the chat or upload one.
class CvStartPage extends StatelessWidget {
  const CvStartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBackBar(title: tr('CV Үүсгэх')),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                spacing: AppSpacing.lgWide,
                children: [
                  FadeSlideIn(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.md,
                      children: [
                        Text(
                          tr('Таны дараагийн боломж эндээс.'),
                          style: AppTextStyles.h5,
                        ),
                        Text(
                          tr(
                            'Мэргэжлийн CV-гээ AI туслахтай хэдхэн минутын дотор бэлдээрэй.',
                          ),
                          style: AppTextStyles.body2.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    spacing: AppSpacing.lg,
                    children: [
                      FadeSlideIn.staggered(
                        index: 1,
                        child: CvOptionCard(
                          icon: AppAssets.chatMessage,
                          eyebrow: tr('ШИНЭЭР ЭХЛЭХ'),
                          title: tr('Шинэ CV AI туслахтай үүсгэх'),
                          caption: tr('Асуултад хариулаад CV-гээ бүтээх'),
                          arrow: AppAssets.arrowRight,
                          onTap: () => context.push(Routes.cvChat),
                        ),
                      ),
                      FadeSlideIn.staggered(
                        index: 2,
                        child: CvOptionCard(
                          icon: AppAssets.cvFile,
                          eyebrow: tr('БЭЛЭН CV'),
                          title: tr('Файл оруулан AI-аар засах'),
                          caption: tr('PDF эсвэл Word файлаа шинэчлэх'),
                          arrow: AppAssets.arrowRight,
                          onTap: () => context.push(Routes.cvUpload),
                        ),
                      ),
                    ],
                  ),
                  FadeSlideIn.staggered(
                    index: 3,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: AppSpacing.sm,
                      children: [
                        appSvg(AppAssets.shieldFile, width: 24, height: 24),
                        Text(
                          tr('Таны мэдээлэл найдвартай хамгаалагдана'),
                          style: AppTextStyles.caption2,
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
    );
  }
}
