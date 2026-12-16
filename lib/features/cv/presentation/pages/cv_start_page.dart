import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_top_bar.dart';
import '../widgets/cv_cards.dart';

/// "Таны дараагийн боломж эндээс.": build a CV in the chat or upload one.
class CvStartPage extends StatelessWidget {
  const CvStartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const AppTopBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                spacing: AppSpacing.lgWide,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.md,
                    children: [
                      const Text(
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
                  Column(
                    spacing: AppSpacing.lg,
                    children: [
                      CvOptionCard(
                        icon: AppAssets.chatMessage,
                        eyebrow: 'ШИНЭЭР ЭХЛЭХ',
                        title: 'Шинэ CV AI туслахтай үүсгэх',
                        caption: 'Асуултад хариулаад CV-гээ бүтээх',
                        arrow: AppAssets.arrowRight,
                        onTap: () => context.push(Routes.cvChat),
                      ),
                      CvOptionCard(
                        icon: AppAssets.cvFile,
                        eyebrow: 'БЭЛЭН CV',
                        title: 'Файл оруулан AI-аар засах',
                        caption: 'PDF эсвэл Word файлаа шинэчлэх',
                        arrow: AppAssets.arrowRight,
                        onTap: () => context.push(Routes.cvUpload),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: AppSpacing.sm,
                    children: [
                      SvgPicture.asset(
                        AppAssets.shieldFile,
                        width: 24,
                        height: 24,
                      ),
                      const Text(
                        'Таны мэдээлэл найдвартай хамгаалагдана',
                        style: AppTextStyles.caption2,
                      ),
                    ],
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
