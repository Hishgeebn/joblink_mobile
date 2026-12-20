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
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/job_listing_card.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../data/home_repository.dart';
import '../cubit/home_cubit.dart';
import '../widgets/home_widgets.dart';
import '../../../../core/l10n/tr.dart';
import '../../../../core/l10n/app_language.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // A new language: a new cubit, so the content loads again, translated.
      key: ValueKey(AppLanguage.current),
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
            final cubit = context.read<HomeCubit>();
            // The pages behind the tiles change these numbers (answering an
            // invitation, uploading a CV...), so count again on the way back.
            Future<void> open(String route) async {
              await context.push(route);
              if (!cubit.isClosed) cubit.load();
            }

            var block = 0;
            Widget enter(Widget child) =>
                FadeSlideIn.staggered(index: block++, child: child);
            return Column(
              children: [
                GreetingBar(
                  name: name.isEmpty ? (s?.cv.firstName ?? '') : name,
                  unread: s?.unread ?? 0,
                  onBell: () => context.go(Routes.notifications),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: cubit.load,
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      children: [
                        AnimatedSize(
                          duration: Motion.medium,
                          curve: Motion.enter,
                          child: state.status == SubmitStatus.failure
                              ? EmptyState(
                                  message: state.error!,
                                  onRetry: cubit.load,
                                )
                              : const SizedBox(width: double.infinity),
                        ),
                        enter(
                          HomeHeading(
                            tr('Таны дараагийн карьер эндээс эхэлнэ.'),
                          ),
                        ),
                        enter(
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                            ),
                            child: AssistantCard(
                              onPressed: () => open(Routes.cv),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        enter(HomeHeading(tr('Миний CV'))),
                        enter(
                          TileGrid(
                            children: [
                              StatTile(
                                label: tr('Үүсгэсэн CV'),
                                icon: AppAssets.documentAdd,
                                iconBackground: AppColors.bgBrandSecondary,
                                value: s?.cvCount,
                                onTap: () => open(Routes.createdCvs),
                              ),
                              StatTile(
                                label: tr('Ярилцлагын урилга'),
                                icon: AppAssets.suitcaseCheck,
                                iconBackground: AppColors.bgBrandSecondary,
                                value: s?.newInvitations,
                                onTap: () => open(Routes.invitations),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        enter(
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                            ),
                            child: StatTile(
                              label: tr('Ярилцлагын бэлтгэл'),
                              icon: AppAssets.chatBubbles,
                              iconBackground: AppColors.bgBrandSecondary,
                              value: s?.practiceDone,
                              chip: tr('Хийсэн дадлагын ярилцлага'),
                              onTap: () => open(Routes.interviewPrep),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        enter(HomeHeading(tr('Үндсэн үйлчилгээ'))),
                        enter(
                          TileGrid(
                            children: [
                              StatTile(
                                label: tr('AI санал болгосон ажил'),
                                icon: AppAssets.suitcase,
                                iconBackground: AppColors.bgBrandSecondary,
                                value: s?.matchingJobs,
                                onTap: () => open(Routes.recommendedJobs),
                              ),
                              StatTile(
                                label: tr('AI-тай CV бүрдүүлэх'),
                                icon: AppAssets.sparkle,
                                iconBackground: AppColors.bgBrandSecondary,
                                background: AppColors.bgPrimaryAlt,
                                value: s?.cv.score,
                                suffix: '%',
                                onTap: () => open(Routes.cvResult),
                              ),
                              StatTile(
                                label: tr('Бэлэн CV оруулах'),
                                icon: AppAssets.cvDocumentWarning,
                                iconBackground: AppColors.bgWarningPrimary,
                                background: AppColors.bgPrimaryAlt,
                                note: tr('Бэлэн CV оруулж ажилд ороорой'),
                                onTap: () => open(Routes.cvUpload),
                              ),
                              StatTile(
                                label: tr('Илгээсэн CV явц хянах'),
                                icon: AppAssets.downloadProcess,
                                iconBackground: AppColors.bgSuccessPrimary,
                                background: AppColors.bgPrimaryAlt,
                                value: s?.applications,
                                onTap: () => open(Routes.applications),
                              ),
                            ],
                          ),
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
