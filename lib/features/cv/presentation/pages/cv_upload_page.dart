import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/motion/motion.dart';

import '../../../../app/routes.dart';
import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../domain/cv_chat.dart';
import '../../domain/cv_data.dart';
import '../cubit/cv_cubits.dart';
import '../widgets/cv_cards.dart';
import '../widgets/cv_checklist.dart';
import '../widgets/cv_progress_header.dart';
import '../../../../core/theme/app_svg.dart';

/// Upload a CV file to the profile, then see which profile sections are
/// still missing. The file isn't read by AI yet.
class CvUploadPage extends StatelessWidget {
  const CvUploadPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CvUploadCubit(getIt()),
      child: const _CvUploadView(),
    );
  }
}

class _CvUploadView extends StatelessWidget {
  const _CvUploadView();

  /// The API takes up to 5 MB.
  static const _maxBytes = 5 * 1024 * 1024;

  Future<void> _pick(BuildContext context) async {
    final cubit = context.read<CvUploadCubit>();
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'doc', 'docx'],
    );
    final file = files.firstOrNull;
    if (file == null || file.path == null) return;
    if (await File(file.path!).length() > _maxBytes) {
      if (context.mounted) {
        context.showMessage('Файл хэт том байна (хамгийн ихдээ 5 MB).');
      }
      return;
    }
    await cubit.upload(path: file.path!, name: file.name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const AppBackBar(title: 'CV файл'),
          Expanded(
            child: BlocConsumer<CvUploadCubit, SubmitState<CvData>>(
              listener: (context, state) {
                if (state.status == SubmitStatus.failure) {
                  context.showMessage(state.error!);
                }
              },
              builder: (context, state) {
                final data = state.data;
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    const CvProgressHeader(step: 1),
                    const SizedBox(height: AppSpacing.lgWide),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              data == null
                                  ? 'Илүү сайн CV.\nИлүү олон боломж.'
                                  : 'Таны CV хадгалагдлаа.',
                              style: AppTextStyles.h4,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              data == null
                                  ? 'CV файлаа профайлдаа хадгалаад, дутуу мэдээллээ\nAI туслахтай нөхөөрэй.'
                                  : 'Профайлын мэдээллээ бүрэн болгосноор\nилүү тохирох ажил санал болгоно.',
                              style: AppTextStyles.caption2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    DashedBox(
                      onTap: state.isLoading ? null : () => _pick(context),
                      child: FadeSwitcher(
                        alignment: Alignment.center,
                        child: _DropZoneContent(
                          key: ValueKey((state.isLoading, data == null)),
                          loading: state.isLoading,
                          fileName: data == null
                              ? null
                              : context.read<CvUploadCubit>().fileName,
                        ),
                      ),
                    ),
                    if (data != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      FadeSlideIn(child: CvChecklist(data: data)),
                      const SizedBox(height: AppSpacing.md),
                      FadeSlideIn(
                        delay: Motion.staggerDelay(Motion.maxStaggered),
                        child: _MissingCard(data: data),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DropZoneContent extends StatelessWidget {
  const _DropZoneContent({super.key, required this.loading, this.fileName});

  final bool loading;
  final String? fileName;

  @override
  Widget build(BuildContext context) {
    final done = fileName != null;
    final caption = AppTextStyles.caption1.copyWith(
      color: AppColors.textTertiary,
    );
    return Column(
      spacing: 14,
      children: [
        FadeSlideIn(
          // The check pops in once the file is saved.
          scale: done ? 0.6 : 1,
          offset: Offset.zero,
          duration: Motion.slow,
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.btnPrimary,
              shape: BoxShape.circle,
            ),
            child: loading
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : appSvg(
                    done ? AppAssets.checkWhite : AppAssets.cloudUpload,
                    width: 24,
                    height: 24,
                  ),
          ),
        ),
        Text(
          done ? fileName!.toUpperCase() : 'Файлаа энд оруулна уу',
          style: AppTextStyles.body2Medium.copyWith(
            color: AppColors.textBrandHover,
          ),
          textAlign: TextAlign.center,
        ),
        if (done)
          Text('Файл амжилттай орлоо', style: caption)
        else ...[
          Text('Дарж төхөөрөмжөөс сонгоно уу', style: caption),
          Text('PDF, DOC, DOCX - 5MB хүртэл', style: caption),
        ],
      ],
    );
  }
}

/// "n дутуу мэдээлэл байна" with a button into the chat for just those
/// questions, or straight on to the result when nothing is missing.
class _MissingCard extends StatelessWidget {
  const _MissingCard({required this.data});

  final CvData data;

  @override
  Widget build(BuildContext context) {
    final missing = CvStep.missingFrom(data);
    final questions = missing.where((s) => s != CvStep.experience).length;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgBrandSecondary,
        border: Border.all(color: AppColors.fgDisabled, width: 2),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        spacing: 14,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: appSvg(
                  AppAssets.messageChatBrand,
                  width: 24,
                  height: 24,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.sm,
                  children: [
                    Text(
                      questions == 0
                          ? 'Мэдээлэл бүрэн байна'
                          : '$questions дутуу мэдээлэл байна',
                      style: AppTextStyles.caption1Bold.copyWith(
                        color: AppColors.textBrandHover,
                      ),
                    ),
                    Text(
                      questions == 0
                          ? 'CV-гээ урьдчилж харах боломжтой'
                          : 'AI туслахтай $questions асуулт бөглөх',
                      style: AppTextStyles.caption2Medium.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppButton(
            label: questions == 0 ? 'Үргэлжлүүлэх' : 'Дутуу асуулт нөхөх',
            trailingIcon: questions == 0 ? null : AppAssets.arrowRightWhite,
            onPressed: () => questions == 0
                ? context.pushReplacement(Routes.cvResult)
                : context.pushReplacement(Routes.cvChat, extra: missing),
          ),
        ],
      ),
    );
  }
}
