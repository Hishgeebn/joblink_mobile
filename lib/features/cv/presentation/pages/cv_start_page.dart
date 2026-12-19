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

/// "Таны дараагийн боломж эндээс.": build a CV in the chat or upload one.
class CvStartPage extends StatelessWidget {
  const CvStartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const AppBackBar(title: 'CV Үүсгэх'),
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
                          'Таны дараагийн боломж эндээс.',
                          style: AppTextStyles.h5,
                        ),
                        Text(
                          'Мэргэжлийн CV-гээ AI туслахтай хэдхэн минутын дотор бэлдээрэй.',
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
                          eyebrow: 'ШИНЭЭР ЭХЛЭХ',
                          title: 'Шинэ CV AI туслахтай үүсгэх',
                          caption: 'Асуултад хариулаад CV-гээ бүтээх',
                          arrow: AppAssets.arrowRight,
                          onTap: () => context.push(Routes.cvChat),
                        ),
                      ),
                      FadeSlideIn.staggered(
                        index: 2,
                        child: CvOptionCard(
                          icon: AppAssets.cvFile,
                          eyebrow: 'БЭЛЭН CV',
                          title: 'Файл оруулан AI-аар засах',
                          caption: 'PDF эсвэл Word файлаа шинэчлэх',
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
                          'Таны мэдээлэл найдвартай хамгаалагдана',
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
