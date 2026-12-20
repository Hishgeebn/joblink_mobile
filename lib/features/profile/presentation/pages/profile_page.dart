import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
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
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../cv/domain/cv_chat.dart';
import '../../../cv/domain/cv_data.dart';
import '../../../cv/presentation/cubit/cv_cubits.dart';
import '../widgets/settings_widgets.dart';
import '../../../../core/l10n/tr.dart';

/// The "Профайл" tab.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthCubit c) => c.state.user);
    return BlocProvider(
      create: (_) => CvDataCubit(getIt())..load(),
      child: Scaffold(
        body: Column(
          children: [
            AppBackBar(title: tr('Профайл'), showBack: false),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.md,
                    children: staggered([
                      _UserCard(
                        name: user?.displayName ?? '',
                        email: user?.email ?? '',
                        photo: user?.photo,
                        onEdit: () => context.push(Routes.personalInfo),
                      ),
                      BlocBuilder<CvDataCubit, SubmitState<CvData>>(
                        builder: (context, state) =>
                            _CvCompletion(data: state.data),
                      ),
                      Text(
                        tr('Миний Тохиргоо'),
                        style: AppTextStyles.body1Bold.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                      SettingsCard(
                        gap: AppSpacing.lg,
                        children: [
                          SettingsRow(
                            icon: AppAssets.settingsRound,
                            label: tr('Аппын тохиргоо'),
                            onTap: () => context.push(Routes.settings),
                          ),
                          SettingsRow(
                            icon: AppAssets.shieldPlus,
                            label: tr('Нууцлал ба аюулгүй байдал'),
                            onTap: () => context.push(Routes.settings),
                          ),
                          SettingsRow(
                            icon: AppAssets.infoHexagon,
                            label: tr('Тусламж'),
                            onTap: () => context.showMessage(
                              tr('Тусламжийн хэсэг удахгүй нэмэгдэнэ.'),
                            ),
                          ),
                        ],
                      ),
                      Pressable(
                        child: OutlinedButton.icon(
                          onPressed: () => context.read<AuthCubit>().signOut(),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFEF4444)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.sm,
                            ),
                          ),
                          icon: appSvg(AppAssets.logout, width: 24, height: 24),
                          label: Text(
                            tr('Гарах'),
                            style: AppTextStyles.body2.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ),
                    ]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({
    required this.name,
    required this.email,
    required this.onEdit,
    this.photo,
  });

  final String name;
  final String email;
  final String? photo;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 110),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        spacing: AppSpacing.lg,
        children: [
          ProfileAvatar(photo: photo),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  name,
                  style: AppTextStyles.body2Bold.copyWith(
                    color: AppColors.textBrand,
                  ),
                ),
                Text(
                  email,
                  style: AppTextStyles.caption2Medium.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
                // Every account here has confirmed its email (sign-up code
                // or Google), hence always shown.
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgSuccessPrimary,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    tr('Баталгаажсан бүртгэл'),
                    style: AppTextStyles.caption2.copyWith(
                      color: AppColors.success,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            tooltip: tr('Засах'),
            icon: appSvg(AppAssets.penEdit, width: 24, height: 24),
          ),
        ],
      ),
    );
  }
}

/// The user's photo in a rounded square, or the person icon.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    this.photo,
    this.size = 56,
    this.radius = AppRadius.button,
  });

  final String? photo;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: size,
        height: size,
        color: AppColors.bgBrandSecondary,
        alignment: Alignment.center,
        child: photo == null
            ? appSvg(AppAssets.profileUser, width: 24, height: 24)
            : CachedNetworkImage(
                imageUrl: photo!,
                width: size,
                height: size,
                fit: BoxFit.cover,
              ),
      ),
    );
  }
}

/// "CV бүрдүүлэлт": the profile score with a bar and a way to finish it.
class _CvCompletion extends StatelessWidget {
  const _CvCompletion({this.data});

  final CvData? data;

  @override
  Widget build(BuildContext context) {
    final score = data?.score ?? 0;
    final done = score == 100;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(tr('CV бүрдүүлэлт'), style: AppTextStyles.body2Medium),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: [
              Row(
                children: [
                  Expanded(
                    child: data == null
                        ? Text('–', style: AppTextStyles.h6)
                        : CountUp(
                            value: score,
                            style: AppTextStyles.h6,
                            format: (n) => '${n.round()}%',
                          ),
                  ),
                  Text(
                    done ? tr('Бүрэн') : tr('Сайжруулах шаардлагатай'),
                    style: AppTextStyles.caption1Medium.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.xxxl),
                // Fills from empty when the score arrives, with the count.
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: score / 100),
                  duration: Motion.reduced(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  builder: (_, value, _) => LinearProgressIndicator(
                    value: value,
                    minHeight: 8,
                    backgroundColor: AppColors.fgSecondaryHover,
                    color: done ? AppColors.success : AppColors.fgWarning,
                  ),
                ),
              ),
            ],
          ),
          Text(
            tr('Профайлаа бүрэн бөглөж ажлын боломжоо нэмэгдүүлээрэй.'),
            style: AppTextStyles.caption2,
          ),
          Pressable(
            child: Material(
              color: AppColors.btnPrimary,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  final missing = data == null
                      ? null
                      : CvStep.missingFrom(data!);
                  if (missing == null || missing.isEmpty) {
                    context.push(Routes.cvResult);
                  } else {
                    context.push(Routes.cvChat, extra: missing);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: AppSpacing.xs,
                    children: [
                      Text(
                        tr('CV Гүйцээх'),
                        style: AppTextStyles.body2.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      appSvg(
                        AppAssets.arrowRightWhiteMd,
                        width: 24,
                        height: 24,
                      ),
                    ],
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
