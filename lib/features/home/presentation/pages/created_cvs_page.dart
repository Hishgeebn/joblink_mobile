import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/routes.dart';
import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/job_listing_card.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../../profile/data/profile_repository.dart';
import '../../../cv/domain/cv_data.dart';
import '../../../cv/presentation/cubit/cv_cubits.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/l10n/tr.dart';

/// "Үүсгэсэн CV": the CV built from the profile, and the uploaded file.
class CreatedCvsPage extends StatelessWidget {
  const CreatedCvsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CvDataCubit(getIt())..load(),
      child: Scaffold(
        body: Column(
          children: [
            AppBackBar(title: tr('Үүсгэсэн CV')),
            Expanded(
              child: BlocBuilder<CvDataCubit, SubmitState<CvData>>(
                builder: (context, state) {
                  final data = state.data;
                  if (state.status == SubmitStatus.failure) {
                    return EmptyState(
                      message: state.error!,
                      onRetry: context.read<CvDataCubit>().load,
                    );
                  }
                  if (data == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final file = data.resumeUrl;
                  final fileName = file == null
                      ? ''
                      : Uri.decodeComponent(Uri.parse(file).pathSegments.last);
                  void openFile() => launchUrl(
                    Uri.parse(file!),
                    mode: LaunchMode.externalApplication,
                  );
                  return ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    children: [
                      // "CV Title": 14px here, smaller than SectionTitle.
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              tr('Нийт {0} CV', [file == null ? 1 : 2]),
                              style: AppTextStyles.body2Bold.copyWith(
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.push(Routes.cv),
                            child: Text(
                              tr('+ Шинэ CV үүсгэх'),
                              style: AppTextStyles.caption1.copyWith(
                                color: AppColors.textBrandHover,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      FadeSlideIn.staggered(
                        index: 0,
                        child: _CvCard(
                          title: tr('Миний CV'),
                          facts: [
                            (
                              tr('Шинэчилсэн'),
                              data.updatedAt == null
                                  ? '–'
                                  : Fmt.date(data.updatedAt!),
                            ),
                            (tr('Бөглөлт'), '${data.score}%'),
                          ],
                          complete: data.score == 100,
                          onView: () => context.push(Routes.cvResult),
                          onDownload: () => _downloadProfile(context),
                        ),
                      ),
                      if (file != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        FadeSlideIn.staggered(
                          index: 1,
                          child: _CvCard(
                            title: fileName,
                            facts: [
                              (tr('Төрөл'), tr('Оруулсан файл')),
                              (
                                tr('Формат'),
                                fileName.split('.').last.toUpperCase(),
                              ),
                            ],
                            complete: true,
                            onView: openFile,
                            onDownload: openFile,
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The profile CV as a PDF (the API's export of the profile), to share or
/// save.
Future<void> _downloadProfile(BuildContext context) async {
  try {
    final file = await getIt<ProfileRepository>().exportPdf(
      name: 'monday-cv.pdf',
    );
    await SharePlus.instance.share(
      ShareParams(
        files: [file],
        fileNameOverrides: [file.name],
        title: file.name,
      ),
    );
  } catch (e) {
    if (context.mounted) context.showMessage(ApiException.from(e).message);
  }
}

class _CvCard extends StatelessWidget {
  const _CvCard({
    required this.title,
    required this.facts,
    required this.complete,
    required this.onView,
    this.onDownload,
  });

  final String title;
  final List<(String, String)> facts;
  final bool complete;
  final VoidCallback onView;

  /// The download icon in the corner.
  final VoidCallback? onDownload;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        spacing: AppSpacing.md,
        children: [
          Row(
            spacing: AppSpacing.md,
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.bgBrandSecondary,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: appSvg(AppAssets.office, width: 24, height: 24),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.body2Bold,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text('CV PREVIEW', style: AppTextStyles.caption2),
                  ],
                ),
              ),
              if (onDownload != null)
                IconButton(
                  onPressed: onDownload,
                  tooltip: tr('Татах'),
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  constraints: const BoxConstraints.tightFor(
                    width: 40,
                    height: 40,
                  ),
                  icon: appSvg(AppAssets.moreActions, width: 24, height: 24),
                ),
            ],
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < facts.length; i++)
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bgBrandPrimary,
                          border: i == 0
                              ? null
                              : Border(
                                  left: BorderSide(
                                    color: AppColors.borderPrimary,
                                  ),
                                ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(facts[i].$1, style: AppTextStyles.caption2),
                            Text(
                              facts[i].$2,
                              style: AppTextStyles.caption2.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Row(
            children: [
              Container(
                width: 84,
                // As tall as "Харах" beside it.
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: complete
                      ? AppColors.bgSuccessSecondary
                      : AppColors.bgWarningPrimary,
                  borderRadius: BorderRadius.circular(AppRadius.xxxl),
                ),
                child: Text(
                  complete ? tr('Идэвхтэй') : tr('Дутуу'),
                  style: AppTextStyles.caption2.copyWith(
                    color: complete ? AppColors.success : AppColors.fgWarning,
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                height: 32,
                child: TextButton.icon(
                  onPressed: onView,
                  iconAlignment: IconAlignment.end,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                  ),
                  icon: appSvg(
                    AppAssets.chevronRightBrand,
                    width: 24,
                    height: 24,
                  ),
                  label: Text(
                    tr('Харах'),
                    style: AppTextStyles.caption1.copyWith(
                      color: AppColors.textBrandStrong,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
