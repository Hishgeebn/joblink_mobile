import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/status_tag.dart';
import '../widgets/settings_widgets.dart';
import '../../../../shared/widgets/radio_dot.dart';
import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/tr.dart';

/// "Хэлний тохиргоо": Mongolian, English or Chinese, for the whole app.
/// "Хадгалах" applies it; jobs and companies written in another language
/// then come translated by the API.
class LanguagePage extends StatefulWidget {
  const LanguagePage({super.key});

  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage> {
  late AppLanguage _picked = context.read<LanguageCubit>().state;

  // The flag, the name in the current language and in its own.
  static const _languages = [
    (AppLanguage.mn, AppAssets.flagMn, 'Монгол хэл', 'Монгол'),
    (AppLanguage.en, AppAssets.flagEn, 'Англи хэл', 'English'),
    (AppLanguage.zh, AppAssets.flagCn, 'Хятад хэл', '中文'),
  ];

  void _save() {
    final cubit = context.read<LanguageCubit>();
    context.pop();
    if (_picked != cubit.state) cubit.use(_picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBackBar(title: tr('Хэлний тохиргоо')),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              children: [
                Text(
                  tr('Хэлээ сонгоно уу'),
                  style: AppTextStyles.body1Bold.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
                Text(
                  tr('Аппликейшн ашиглах үндсэн хэлээ сонгоорой.'),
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
                              tr('Боломжит хэлүүд'),
                              style: AppTextStyles.body1Bold.copyWith(
                                color: AppColors.onSurface,
                              ),
                            ),
                          ),
                          StatusTag(
                            label: tr('{0} хэл', [_languages.length]),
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
                        for (final (language, flag, name, native) in _languages)
                          _Language(
                            flag: flag,
                            name: tr(name),
                            native: native,
                            selected: _picked == language,
                            onTap: () => setState(() => _picked = language),
                          ),
                      ]),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(label: tr('Хадгалах'), onPressed: _save),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    tr('Хэлний өөрчлөлт аппликейшний бүх хэсэгт хэрэгжинэ.'),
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
    required this.onTap,
  });

  final String flag;
  final String name;
  final String native;
  final bool selected;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: AnimatedOpacity(
        duration: Motion.fast,
        opacity: selected ? 1 : 0.6,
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
                  tr('Одоогийн сонголт'),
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
