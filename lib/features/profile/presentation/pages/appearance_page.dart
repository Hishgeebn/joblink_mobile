import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../widgets/settings_widgets.dart';
import '../../../../shared/widgets/radio_dot.dart';
import '../../../../core/l10n/tr.dart';

/// "Гадаад төрх": light or dark, and the accent colour.
class AppearancePage extends StatefulWidget {
  const AppearancePage({super.key});

  @override
  State<AppearancePage> createState() => _AppearancePageState();
}

class _AppearancePageState extends State<AppearancePage> {
  late ThemeSettings _choice = context.read<ThemeCubit>().state;

  /// Times each option (accent, or light/dark) has been picked, so only the
  /// newly picked one pops, not the one it replaced.
  final _picks = <Object, int>{};

  void _pick(ThemeSettings choice, Object option) => setState(() {
    _choice = choice;
    _picks[option] = (_picks[option] ?? 0) + 1;
  });

  @override
  Widget build(BuildContext context) {
    final current = context.select((ThemeCubit c) => c.state);
    return Scaffold(
      body: Column(
        children: [
          AppBackBar(title: tr('Гадаад төрх')),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              children: staggered([
                Text(
                  tr('Аппаа өөрийнхөөрөө тохируулаарай'),
                  style: AppTextStyles.body1Bold.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
                Text(
                  tr('Өөрт таалагдсан өнгө, загвараа сонгоно уу.'),
                  style: AppTextStyles.caption2Medium.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lgWide),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    tr('1.Дэлгэцийн горим'),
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
                        pops: _picks[false],
                        onTap: () => _pick(
                          ThemeSettings(dark: false, accent: _choice.accent),
                          false,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _ModeCard(
                        dark: true,
                        selected: _choice.dark,
                        pops: _picks[true],
                        onTap: () => _pick(
                          ThemeSettings(dark: true, accent: _choice.accent),
                          true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lgWide),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    tr('2.Системийн өнгө өөрчлөгч'),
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
                      Pressable(
                        scale: 0.85,
                        haptic: true,
                        onTap: () => _pick(
                          ThemeSettings(dark: _choice.dark, accent: accent),
                          accent,
                        ),
                        child: PopOnChange(
                          trigger: _picks[accent],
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
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                // Nothing to save until something differs from what's in use.
                AppButton(
                  label: tr('Хадгалах'),
                  onPressed: _choice == current
                      ? null
                      : () {
                          context.read<ThemeCubit>().apply(_choice);
                          context.pop();
                        },
                ),
              ]),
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
    this.pops,
  });

  final bool dark;
  final bool selected;
  final VoidCallback onTap;

  /// Changes each time this card is picked, to pop its radio.
  final int? pops;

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
    return Pressable(
      onTap: onTap,
      haptic: true,
      child: AnimatedContainer(
        duration: Motion.reduced(context) ? Duration.zero : Motion.medium,
        curve: Motion.enter,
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
                PopOnChange(
                  trigger: pops,
                  child: RadioDot(selected: selected),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
