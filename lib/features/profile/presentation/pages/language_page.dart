import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../../../shared/widgets/status_tag.dart';
import '../widgets/settings_widgets.dart';
import '../../../../shared/widgets/radio_dot.dart';

/// "Хэлний тохиргоо". Only Mongolian exists so far; the others are shown as
/// coming.
class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const AppBackBar(title: 'Хэлний тохиргоо'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              children: [
                Text(
                  'Хэлээ сонгоно уу',
                  style: AppTextStyles.body1Bold.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
                Text(
                  'Аппликейшн ашиглах үндсэн хэлээ сонгоорой.',
                  style: AppTextStyles.caption2Medium.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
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
                              'Боломжит хэлүүд',
                              style: AppTextStyles.body1Bold.copyWith(
                                color: AppColors.onSurface,
                              ),
                            ),
                          ),
                          StatusTag(
                            label: '1 хэл',
                            color: AppColors.success,
                            background: AppColors.bgSuccessPrimary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xs,
                            ),
                            medium: true,
                          ),
                        ],
                      ),
                      ...staggered(base: Motion.stagger * 2, [
                        const _Language(
                          flag: AppAssets.flagMn,
                          name: 'Монгол хэл',
                          native: 'Mongolian',
                          selected: true,
                        ),
                        _Language(
                          flag: AppAssets.flagEn,
                          name: 'Англи Хэл',
                          native: 'English · удахгүй',
                          onTap: () => context.showMessage(
                            'Англи хэл удахгүй нэмэгдэнэ.',
                          ),
                        ),
                        _Language(
                          flag: AppAssets.flagCn,
                          name: 'Хятад Хэл',
                          native: 'Chinese · удахгүй',
                          onTap: () => context.showMessage(
                            'Хятад хэл удахгүй нэмэгдэнэ.',
                          ),
                        ),
                      ]),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(label: 'Хадгалах', onPressed: () => context.pop()),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    'Хэлний өөрчлөлт аппликейшний бүх хэсэгт хэрэгжинэ.',
                    style: AppTextStyles.caption2Bold.copyWith(
                      color: AppColors.textTertiary,
                    ),
                    textAlign: TextAlign.center,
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

class _Language extends StatelessWidget {
  const _Language({
    required this.flag,
    required this.name,
    required this.native,
    this.selected = false,
    this.onTap,
  });

  final String flag;
  final String name;
  final String native;
  final bool selected;

  /// For the languages still to come: says so.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      enabled: onTap != null,
      child: Opacity(
        opacity: selected ? 1 : 0.5,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            color: AppColors.bgPrimary,
            border: Border.all(
              color: selected
                  ? AppColors.bgContainer
                  : AppColors.actionBorderBrand,
            ),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Row(
                spacing: AppSpacing.md,
                children: [
                  ClipOval(
                    child: Image.asset(
                      flag,
                      width: 24,
                      height: 24,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.sm,
                      children: [
                        Text(
                          name,
                          style: AppTextStyles.body2Bold.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                        Text(
                          native,
                          style: AppTextStyles.caption1Medium.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: RadioDot(selected: selected),
                  ),
                ],
              ),
              if (selected)
                Text(
                  'Одоогийн сонголт',
                  style: AppTextStyles.caption2Bold.copyWith(
                    color: AppColors.textBrand,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
