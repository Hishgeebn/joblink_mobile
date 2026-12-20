import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/job.dart';
import '../../domain/job_filters.dart';
import '../../../../core/l10n/tr.dart';

/// "Шүүлтүүр" sheet. Completes with the chosen filters, or null if dismissed.
/// [countFor] tells the button how many jobs the current choice shows.
Future<JobFilters?> showFilterSheet(
  BuildContext context, {
  required JobFilters initial,
  required Future<int> Function(JobFilters) countFor,
}) {
  return showModalBottomSheet<JobFilters>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.bgPrimary,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (_) => _FilterSheet(initial: initial, countFor: countFor),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial, required this.countFor});

  final JobFilters initial;
  final Future<int> Function(JobFilters) countFor;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late JobFilters _f = widget.initial;
  int? _count;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _recount();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _set(JobFilters f) {
    setState(() => _f = f);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _recount);
  }

  Future<void> _recount() async {
    final asked = _f;
    try {
      final n = await widget.countFor(asked);
      if (mounted && asked == _f) setState(() => _count = n);
    } catch (_) {
      if (mounted) setState(() => _count = null);
    }
  }

  Set<String> _toggle(Set<String> set, String v) =>
      set.contains(v) ? ({...set}..remove(v)) : {...set, v};

  @override
  Widget build(BuildContext context) {
    final min = _f.salaryMin ?? 0;
    final max = _f.salaryMax ?? salaryCeiling;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      builder: (context, scroll) => Column(
        children: [
          Expanded(
            child: ListView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderPrimary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(tr('Шүүлтүүр'), style: AppTextStyles.h6),
                _Group(
                  title: tr('Ангилал'),
                  options: categoryLabels,
                  isOn: _f.categories.contains,
                  onTap: (v) =>
                      _set(_f.copyWith(categories: _toggle(_f.categories, v))),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: Text(tr('Цалин'), style: AppTextStyles.body2Bold),
                    ),
                    Text(
                      '${min == 0 ? '0 ₮' : Fmt.money(min)} — ${max >= salaryCeiling ? '${Fmt.money(salaryCeiling)}+' : Fmt.money(max)}',
                      style: AppTextStyles.body2Bold.copyWith(
                        color: AppColors.textBrandStrong,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 4,
                    activeTrackColor: AppColors.btnPrimary,
                    inactiveTrackColor: AppColors.borderPrimary,
                    thumbColor: Colors.white,
                    overlayShape: SliderComponentShape.noOverlay,
                    rangeThumbShape: const RoundRangeSliderThumbShape(
                      enabledThumbRadius: 10,
                      elevation: 1,
                    ),
                  ),
                  child: RangeSlider(
                    values: RangeValues(min, max),
                    max: salaryCeiling,
                    divisions: 20,
                    onChanged: (v) =>
                        _set(_f.copyWith(salaryMin: v.start, salaryMax: v.end)),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '0 ₮',
                      style: AppTextStyles.caption1Medium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '${Fmt.money(salaryCeiling)}+',
                      style: AppTextStyles.caption1Medium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                _Group(
                  title: tr('Байршил'),
                  options: {
                    for (final c in [...cityChips, remoteChip]) c: tr(c),
                  },
                  isOn: (v) => _f.place == v,
                  onTap: (v) =>
                      _set(_f.copyWith(place: () => _f.place == v ? null : v)),
                ),
                _Group(
                  title: tr('Ажлын төрөл'),
                  options: workloadLabels,
                  isOn: (v) => _f.workload == v,
                  onTap: (v) => _set(
                    _f.copyWith(workload: () => _f.workload == v ? null : v),
                  ),
                ),
                _Group(
                  title: tr('Туршлага'),
                  options: experienceLabels,
                  isOn: _f.experience.contains,
                  onTap: (v) =>
                      _set(_f.copyWith(experience: _toggle(_f.experience, v))),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              20,
              AppSpacing.lg,
              20,
              AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
            ),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.borderPrimary)),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [
                  Expanded(
                    child: AppButton(
                      label: tr('Цэвэрлэх'),
                      variant: AppButtonVariant.outlined,
                      onPressed: () => _set(const JobFilters()),
                    ),
                  ),
                  Expanded(
                    child: PopOnChange(
                      trigger: _count,
                      scale: 1.06,
                      child: AppButton(
                        label: _count == null
                            ? tr('Харах')
                            : tr('{0} ажил харах', [_count]),
                        onPressed: () => Navigator.of(context).pop(_f),
                      ),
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

/// A titled group of chips ("Chip": default or active).
class _Group extends StatelessWidget {
  const _Group({
    required this.title,
    required this.options,
    required this.isOn,
    required this.onTap,
  });

  final String title;
  final Map<String, String> options;
  final bool Function(String) isOn;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Text(title, style: AppTextStyles.body2Bold),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final MapEntry(:key, :value) in options.entries)
                _Chip(label: value, on: isOn(key), onTap: () => onTap(key)),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Chip": default (outlined) or active (brand), easing between the two.
class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = Motion.reduced(context) ? Duration.zero : Motion.fast;
    return Semantics(
      button: true,
      selected: on,
      child: Pressable(
        onTap: onTap,
        scale: 0.94,
        haptic: true,
        child: AnimatedContainer(
          duration: duration,
          curve: Motion.enter,
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: AppSpacing.sm,
          ),
          decoration: ShapeDecoration(
            color: on ? AppColors.btnPrimary : AppColors.bgPrimary,
            shape: StadiumBorder(
              side: BorderSide(
                color: on ? AppColors.btnPrimary : AppColors.borderPrimary,
              ),
            ),
          ),
          child: AnimatedDefaultTextStyle(
            duration: duration,
            style: AppTextStyles.caption1Medium.copyWith(
              color: on ? Colors.white : AppColors.textSecondary,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
