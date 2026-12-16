import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/job_listing_card.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../data/home_repository.dart';
import '../cubit/home_cubit.dart';
import '../widgets/home_widgets.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeCubit(getIt())..load(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final name = context.select((AuthCubit c) => c.state.user?.firstName ?? '');
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemOverlay,
      child: Scaffold(
        body: BlocBuilder<HomeCubit, SubmitState<HomeSummary>>(
          builder: (context, state) {
            final s = state.data;
            String count(int? Function(HomeSummary) pick) =>
                s == null ? '–' : '${pick(s)}';
            return Column(
              children: [
                GreetingBar(
                  name: name.isEmpty ? (s?.cv.firstName ?? '') : name,
                  unread: s?.unread ?? 0,
                  onBell: () => context.go(Routes.notifications),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: context.read<HomeCubit>().load,
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      children: [
                        if (state.status == SubmitStatus.failure)
                          EmptyState(
                            message: state.error!,
                            onRetry: context.read<HomeCubit>().load,
                          ),
                        const HomeHeading(
                          'Таны дараагийн карьер эндээс эхэлнэ.',
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: AssistantCard(
                            onPressed: () => context.push(Routes.cv),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const HomeHeading('Миний CV'),
                        TileGrid(
                          children: [
                            StatTile(
                              label: 'Үүсгэсэн CV',
                              icon: AppAssets.documentAdd,
                              iconBackground: AppColors.bgBrandSecondary,
                              value: count((s) => s.cvCount),
                              onTap: () => context.push(Routes.createdCvs),
                            ),
                            StatTile(
                              label: 'Ярилцлагын урилга',
                              icon: AppAssets.suitcaseCheck,
                              iconBackground: AppColors.bgBrandSecondary,
                              value: count((s) => s.newInvitations),
                              onTap: () => context.push(Routes.invitations),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const HomeHeading('Үндсэн үйлчилгээ'),
                        TileGrid(
                          children: [
                            StatTile(
                              label: 'AI санал болгосон ажил',
                              icon: AppAssets.suitcase,
                              iconBackground: AppColors.bgBrandSecondary,
                              value: count((s) => s.matchingJobs),
                              onTap: () => context.push(Routes.recommendedJobs),
                            ),
                            StatTile(
                              label: 'AI-тай CV бүрдүүлэх',
                              icon: AppAssets.sparkle,
                              iconBackground: AppColors.bgBrandSecondary,
                              background: AppColors.bgPrimaryAlt,
                              value: s == null ? '–' : '${s.cv.score}%',
                              onTap: () => context.push(Routes.cvResult),
                            ),
                            StatTile(
                              label: 'Бэлэн CV оруулах',
                              icon: AppAssets.cvDocumentWarning,
                              iconBackground: AppColors.bgWarningPrimary,
                              background: AppColors.bgPrimaryAlt,
                              note: 'Бэлэн CV оруулж ажилд ороорой',
                              onTap: () => context.push(Routes.cvUpload),
                            ),
                            StatTile(
                              label: 'Илгээсэн CV явц хянах',
                              icon: AppAssets.downloadProcess,
                              iconBackground: AppColors.bgSuccessPrimary,
                              background: AppColors.bgPrimaryAlt,
                              value: count((s) => s.applications),
                              onTap: () => context.push(Routes.applications),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
