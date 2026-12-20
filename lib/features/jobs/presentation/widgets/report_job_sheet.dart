import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/radio_dot.dart';
import '../../domain/job.dart';
import '../cubit/report_job_cubit.dart';
import '../../../../core/l10n/tr.dart';

/// "Зарын талаар мэдэгдэх": a reason and an optional comment for the platform
/// admins. Completes with true once the report is sent, null if dismissed.
Future<bool?> showReportJobSheet(BuildContext context, {required int jobId}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.bgPrimary,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (_) => BlocProvider(
      create: (_) => ReportJobCubit(getIt(), jobId),
      child: const ReportJobForm(),
    ),
  );
}

/// The sheet's content; needs a [ReportJobCubit] above it.
class ReportJobForm extends StatefulWidget {
  const ReportJobForm({super.key});

  @override
  State<ReportJobForm> createState() => _ReportJobFormState();
}

class _ReportJobFormState extends State<ReportJobForm> {
  final _comment = TextEditingController();
  String? _reason;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _submit() {
    final reason = _reason;
    if (reason == null) return;
    FocusScope.of(context).unfocus();
    context.read<ReportJobCubit>().submit(
      reason: reason,
      comment: _comment.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReportJobCubit, SubmitState<void>>(
      listener: (context, state) {
        if (state.status == SubmitStatus.success) {
          Navigator.of(context).pop(true);
        }
      },
      builder: (context, state) {
        // The sheet covers the page's snackbars, so a failure shows here.
        final error = state.status == SubmitStatus.failure ? state.error : null;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lgWide,
                AppSpacing.md,
                AppSpacing.lgWide,
                AppSpacing.lgWide,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  Text(tr('Зарын талаар мэдэгдэх'), style: AppTextStyles.h6),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    tr(
                      'Энэ зарт юу буруу байгааг сонгоно уу. Админ шалгаж, шаардлагатай бол арга хэмжээ авна.',
                    ),
                    style: AppTextStyles.caption1.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Column(
                    spacing: AppSpacing.sm,
                    children: [
                      for (final (i, MapEntry(:key, :value))
                          in reportReasonLabels.entries.indexed)
                        FadeSlideIn.staggered(
                          index: i,
                          offset: const Offset(0, 8),
                          child: _ReasonTile(
                            label: value,
                            selected: _reason == key,
                            onTap: state.isLoading
                                ? null
                                : () => setState(() => _reason = key),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    label: tr('Нэмэлт тайлбар (заавал биш)'),
                    hint: tr('Юу буруу байгааг товч бичнэ үү'),
                    variant: AppTextFieldVariant.outlined,
                    fillColor: AppColors.bgSecondary,
                    controller: _comment,
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                    minLines: 3,
                    maxLines: 5,
                    maxLength: 1000,
                  ),
                  AnimatedSize(
                    duration: Motion.reduced(context)
                        ? Duration.zero
                        : Motion.medium,
                    curve: Motion.enter,
                    alignment: Alignment.topCenter,
                    child: error == null
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                            child: Text(
                              error,
                              style: AppTextStyles.caption1.copyWith(
                                color: AppColors.error,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: tr('Илгээх'),
                    loading: state.isLoading,
                    onPressed: _reason == null ? null : _submit,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A reason as a bordered row with a radio dot; brand-tinted when picked.
class _ReasonTile extends StatelessWidget {
  const _ReasonTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final duration = Motion.reduced(context) ? Duration.zero : Motion.fast;
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Pressable(
        onTap: onTap,
        enabled: onTap != null,
        scale: 0.98,
        haptic: true,
        child: AnimatedContainer(
          duration: duration,
          curve: Motion.enter,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: selected ? AppColors.bgBrandSecondary : AppColors.bgPrimary,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: selected ? AppColors.btnPrimary : AppColors.borderPrimary,
            ),
          ),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              RadioDot(selected: selected),
              Expanded(child: Text(label, style: AppTextStyles.body2Medium)),
            ],
          ),
        ),
      ),
    );
  }
}
