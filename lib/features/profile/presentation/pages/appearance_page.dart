import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../widgets/settings_widgets.dart';

/// "Гадаад төрх": light or dark, and the accent colour.
class AppearancePage extends StatefulWidget {
  const AppearancePage({super.key});

  @override
  State<AppearancePage> createState() => _AppearancePageState();
}

class _AppearancePageState extends State<AppearancePage> {
  late ThemeSettings _choice = context.read<ThemeCubit>().state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const AppBackBar(title: 'Гадаад төрх'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              children: [
                Text(
                  'Аппаа өөрийнхөөрөө тохируулаарай',
                  style: AppTextStyles.body1Bold.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
                Text(
                  'Өөрт таалагдсан өнгө, загвараа сонгоно уу.',
                  style: AppTextStyles.caption2Medium.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lgWide),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    '1.Дэлгэцийн горим',
                    style: AppTextStyles.body1Bold.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
                Row(
                  spacing: 29,
                  children: [
                    Expanded(
                      child: _ModeCard(
                        dark: false,
                        selected: !_choice.dark,
                        onTap: () => setState(
                          () => _choice = ThemeSettings(
                            dark: false,
                            accent: _choice.accent,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: _ModeCard(
                        dark: true,
                        selected: _choice.dark,
                        onTap: () => setState(
                          () => _choice = ThemeSettings(
                            dark: true,
                            accent: _choice.accent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lgWide),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    '2.Системийн өнгө өөрчлөгч',
                    style: AppTextStyles.body1Bold.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppSpacing.xl,
                  children: [
                    for (final accent in AppAccent.values)
                      GestureDetector(
                        onTap: () => setState(
                          () => _choice = ThemeSettings(
                            dark: _choice.dark,
                            accent: accent,
                          ),
                        ),
                        child: SizedBox.square(
                          dimension: 28,
                          child: Center(
                            child: accent == _choice.accent
                                ? appSvg(
                                    AppAssets.swatch(
                                      accent.name,
                                      selected: true,
                                    ),
                                    width: 28,
                                    height: 28,
                                  )
                                : appSvg(
                                    AppAssets.swatch(accent.name),
                                    width: 24,
                                    height: 24,
                                  ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: 'Хадгалах',
                  onPressed: () {
                    context.read<ThemeCubit>().apply(_choice);
                    context.pop();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A miniature of the app in light or dark, with its radio.
class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.dark,
    required this.selected,
    required this.onTap,
  });

  final bool dark;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const brand = Color(0xFF5D54E0);
    const soft = Color(0xFFE5E3FF);
    final bar = dark ? const Color(0xFFCCC8FF) : brand;
    Widget block(Color c, {double? w, double? h}) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(4),
      ),
    );
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFE5E5E5),
          border: Border.all(
            color: selected ? const Color(0xFF372F96) : const Color(0xFF9F9AFF),
          ),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Column(
          spacing: AppSpacing.md,
          children: [
            Container(
              height: 70,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: dark ? const Color(0xFF372F96) : Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                spacing: AppSpacing.sm,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      block(dark ? bar : soft, w: 16, h: 16),
                      block(bar, w: 59, h: 11),
                    ],
                  ),
                  Expanded(
                    child: block(
                      dark ? const Color(0xFF737373) : soft,
                      w: double.infinity,
                    ),
                  ),
                  Expanded(
                    child: block(dark ? soft : brand, w: double.infinity),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 10,
              children: [
                appSvg(
                  dark ? AppAssets.moonAdd : AppAssets.lightbulb,
                  width: 24,
                  height: 24,
                ),
                Text(
                  dark ? 'Dark' : 'Light',
                  style: AppTextStyles.body2Bold.copyWith(
                    color: const Color(0xFF171717),
                  ),
                ),
                RadioDot(selected: selected),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
