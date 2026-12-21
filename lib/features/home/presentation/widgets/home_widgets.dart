import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../core/l10n/tr.dart';

/// The logo, "Сайн байна уу? / Нэр" and the bell, on white behind the status bar.
class GreetingBar extends StatelessWidget {
  const GreetingBar({
    super.key,
    required this.name,
    required this.unread,
    required this.onBell,
  });

  final String name;
  final int unread;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.bgPrimary,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 58,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: Image.asset(AppAssets.appLogo, width: 44, height: 44),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.xs,
                    children: [
                      Text(
                        tr('Сайн байна уу?'),
                        style: AppTextStyles.caption2Medium.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                      Text(
                        name,
                        style: AppTextStyles.body1Bold.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                Badge(
                  isLabelVisible: unread > 0,
                  label: PopOnChange(trigger: unread, child: Text('$unread')),
                  backgroundColor: AppColors.error,
                  child: Material(
                    color: AppColors.bgBrandSecondary,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onBell,
                      child: SizedBox.square(
                        dimension: 44,
                        child: Center(
                          child: appSvg(
                            AppAssets.homeBell,
                            width: 24,
                            height: 24,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dark brand card with the "AI CAREER ASSISTANT" tag and a button.
class AssistantCard extends StatelessWidget {
  const AssistantCard({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 19,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgContainer,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: AppColors.bgBrandBubble,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.xs,
              children: [
                appSvg(AppAssets.sparkleSm, width: 12, height: 12),
                Text(
                  'AI CAREER ASSISTANT',
                  style: AppTextStyles.caption2Medium.copyWith(
                    color: AppColors.textBrandHover,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('Ирээдүйн карьераа өнөөдөр бүтээ.'),
                style: AppTextStyles.caption1Bold.copyWith(color: Colors.white),
              ),
              Text(
                tr('AI туслахтай CV-гээ хэдхэн минутад бэлдээрэй.'),
                style: AppTextStyles.caption2,
              ),
            ],
          ),
          Pressable(
            child: SizedBox(
              width: double.infinity,
              height: 40,
              child: Material(
                color: AppColors.btnPrimary,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onPressed,
                  child: Center(
                    child: Text(
                      tr('CV үүсгэх'),
                      style: AppTextStyles.body2Bold.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Label, round icon and a big number (or a note) in a white card
/// ("Stat Card / Mobile"). The number counts up when it arrives or changes.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.icon,
    required this.iconBackground,
    this.value,
    this.suffix = '',
    this.note,
    this.background,
    this.chip,
    required this.onTap,
  });

  final String label;
  final String icon;
  final Color iconBackground;

  /// Null while loading ("–"); ignored when there is a [note].
  final num? value;

  /// After the number, e.g. "%".
  final String suffix;
  final String? note;

  /// Defaults to the theme's card colour.
  final Color? background;

  /// A grey pill beside the number; makes the full-width card of the design
  /// ("Ярилцлагын бэлтгэл"): 14px label and a round 40px icon.
  final String? chip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      child: Material(
        color: background ?? AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(AppRadius.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.lg,
              children: [
                Row(
                  crossAxisAlignment: wide
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  spacing: AppSpacing.sm,
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style:
                            (wide
                                    ? AppTextStyles.body2Bold
                                    : AppTextStyles.caption1Bold)
                                .copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                    Container(
                      width: wide ? 40 : 36,
                      height: wide ? 40 : 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: iconBackground,
                        borderRadius: BorderRadius.circular(
                          wide ? AppRadius.xl : AppRadius.md,
                        ),
                      ),
                      child: appSvg(icon, width: 24, height: 24),
                    ),
                  ],
                ),
                if (chip != null)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: _number()),
                      Container(
                        height: 14,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bgSecondary,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Text(
                          chip!,
                          style: AppTextStyles.caption2Medium.copyWith(
                            color: AppColors.fgQuaternary,
                          ),
                        ),
                      ),
                    ],
                  )
                else if (note != null)
                  Text(
                    note!,
                    style: AppTextStyles.caption2Medium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  )
                else
                  _number(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension on StatTile {
  bool get wide => chip != null;

  Widget _number() => value == null
      ? Text('–', style: AppTextStyles.h6)
      : CountUp(
          value: value!,
          style: AppTextStyles.h6,
          format: (n) => '${n.round()}$suffix',
        );
}

/// Black bold section heading ("Миний CV").
class HomeHeading extends StatelessWidget {
  const HomeHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: 10,
    ),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: AppTextStyles.body1Bold.copyWith(color: AppColors.onSurface),
      ),
    ),
  );
}

/// Two tiles per row with 12px gaps.
class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
    child: Column(
      spacing: AppSpacing.md,
      children: [
        for (var i = 0; i < children.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                Expanded(child: children[i]),
                Expanded(
                  child: i + 1 < children.length
                      ? children[i + 1]
                      : const SizedBox(),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
