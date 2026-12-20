import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../data/profile_repository.dart';
import '../cubit/profile_cubits.dart';
import '../widgets/settings_widgets.dart';
import '../../../../core/l10n/tr.dart';

/// "Миний мэдээлэл": download everything as a PDF (DOCX comes later).
class ExportPage extends StatelessWidget {
  const ExportPage({super.key});

  Future<void> _download(BuildContext context) async {
    final cubit = context.read<ProfileActionCubit<void>>();
    await cubit.submit(() async {
      final file = await getIt<ProfileRepository>().exportPdf();
      await SharePlus.instance.share(
        ShareParams(
          files: [file],
          fileNameOverrides: [file.name],
          title: file.name,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final check = appSvg(AppAssets.checkBrandSm, width: 24, height: 24);
    return BlocProvider(
      create: (_) => ProfileActionCubit<void>(),
      child: BlocConsumer<ProfileActionCubit<void>, SubmitState<void>>(
        listener: (context, state) {
          if (state.status == SubmitStatus.failure) {
            context.showMessage(state.error!);
          }
        },
        builder: (context, state) => Scaffold(
          body: Column(
            children: [
              AppBackBar(title: tr('Миний Мэдээлэл'), compact: true),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xxxl,
                  ),
                  children: staggered([
                    ScreenHeading(
                      icon: AppAssets.downloadBox,
                      title: tr('Өөрийн мэдээллээ татаж авах'),
                      caption: tr(
                        'Таны бүртгэлд хадгалагдсан мэдээллийн хуулбарыг татаж авах боломжтой.',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SettingsCard(
                      title: tr('Татаж авах мэдээлэл'),
                      gap: AppSpacing.lgWide,
                      children: [
                        InfoRow(
                          icon: AppAssets.userBrand,
                          title: tr('Хувийн мэдээлэл'),
                          caption: tr('Нэр, овог, холбоо барих мэдээлэл'),
                          trailing: check,
                        ),
                        InfoRow(
                          icon: AppAssets.cvDocument,
                          title: tr('Миний CV'),
                          caption: tr('Үүсгэсэн CV болон профайлын мэдээлэл'),
                          trailing: check,
                        ),
                        InfoRow(
                          icon: AppAssets.suitcase,
                          title: tr('Ажлын мэдээлэл'),
                          caption: tr('Ажлын хүсэлт болон холбогдох мэдээлэл'),
                          trailing: check,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bgPrimary,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.lgWide,
                        children: [
                          Text(
                            tr('Файлын формат'),
                            style: AppTextStyles.body2Bold,
                          ),
                          Row(
                            spacing: AppSpacing.md,
                            children: [
                              Expanded(
                                child: _Format(
                                  icon: AppAssets.fileText,
                                  name: 'PDF',
                                  caption: tr('Уншихад тохиромжтой'),
                                  selected: true,
                                ),
                              ),
                              Expanded(
                                child: _Format(
                                  icon: AppAssets.folder,
                                  name: 'DOCX',
                                  caption: tr('Удахгүй'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Pressable(
                      enabled: !state.isLoading,
                      child: Material(
                        color: AppColors.btnPrimary,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: state.isLoading
                              ? null
                              : () => _download(context),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.md,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: AppSpacing.xs,
                              children: [
                                if (state.isLoading)
                                  const SizedBox.square(
                                    dimension: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                else
                                  appSvg(
                                    AppAssets.downloadWhite,
                                    width: 24,
                                    height: 24,
                                  ),
                                Text(
                                  tr('Мэдээлэл татах'),
                                  style: AppTextStyles.body1Bold.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Format extends StatelessWidget {
  const _Format({
    required this.icon,
    required this.name,
    required this.caption,
    this.selected = false,
  });

  final String icon;
  final String name;
  final String caption;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: selected ? 1 : 0.5,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          color: AppColors.bgPrimary,
          border: Border.all(
            color: selected ? AppColors.strokePrimary : AppColors.borderPrimary,
          ),
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: Column(
          spacing: AppSpacing.sm,
          children: [
            appSvg(icon, width: 24, height: 24),
            Text(name, style: AppTextStyles.body1Bold),
            Text(
              caption,
              style: AppTextStyles.caption1.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
