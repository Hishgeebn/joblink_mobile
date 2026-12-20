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
import '../../../../core/utils/formatters.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/job_listing_card.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../../../shared/widgets/tab_chips.dart';
import '../../../../shared/widgets/refresh_on_tab_return.dart';
import '../../domain/app_notification.dart';
import '../cubit/notifications_cubit.dart';
import '../../../../core/l10n/tr.dart';
import '../../../../core/l10n/app_language.dart';

/// "Мэдэгдэл": today's and earlier notifications, filterable. A tab of the
/// main shell; its back arrow, as in the design, leads home.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // A new language: a new cubit, so the content loads again, translated.
      key: ValueKey(AppLanguage.current),
      create: (_) => NotificationsCubit(getIt())..load(),
      child: const _NotificationsView(),
    );
  }
}

class _NotificationsView extends StatefulWidget {
  const _NotificationsView();

  @override
  State<_NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<_NotificationsView> {
  int _tab = 0;

  bool _shown(AppNotification n) => switch (_tab) {
    1 => !n.isRead,
    2 => n.isInterview || n.kind == 'status_changed',
    _ => true,
  };

  void _open(AppNotification n) {
    context.read<NotificationsCubit>().open(n);
    if (n.interviewId != null) {
      context.push(Routes.invitation(n.interviewId!));
    } else if (n.applicationId != null) {
      context.push(Routes.application(n.applicationId!));
    }
  }

  void _back() => context.canPop() ? context.pop() : context.go(Routes.home);

  /// Fetches older ones as the end of the list comes near, or straight away
  /// when what's shown (say, the few unread ones) doesn't fill the screen.
  bool _onScroll(Notification n) {
    final metrics = switch (n) {
      ScrollNotification(:final metrics) => metrics,
      ScrollMetricsNotification(:final metrics) => metrics,
      _ => null,
    };
    if (metrics != null &&
        metrics.axis == Axis.vertical &&
        metrics.extentAfter < 400) {
      context.read<NotificationsCubit>().loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NotificationsCubit>();
    return RefreshOnTabReturn(
      // New ones may have come in, or been read elsewhere, meanwhile.
      path: Routes.notifications,
      onReturn: cubit.load,
      child: Scaffold(
        body: Column(
          children: [
            AppBackBar(title: tr('Мэдэгдэл'), onBack: _back),
            Expanded(
              child:
                  BlocConsumer<
                    NotificationsCubit,
                    SubmitState<List<AppNotification>>
                  >(
                    // A failed refresh keeps the list; say why.
                    listenWhen: (a, b) =>
                        b.status == SubmitStatus.failure &&
                        b.data != null &&
                        a.status != b.status,
                    listener: (context, state) =>
                        context.showMessage(state.error!),
                    builder: (context, state) {
                      final all = state.data;
                      final items = all?.where(_shown).toList() ?? const [];
                      final today = items
                          .where((n) => Fmt.isToday(n.createdAt))
                          .toList();
                      final earlier = items
                          .where((n) => !Fmt.isToday(n.createdAt))
                          .toList();
                      var index = 0;
                      return NotificationListener<Notification>(
                        onNotification: _onScroll,
                        child: RefreshIndicator(
                          onRefresh: cubit.load,
                          child: ListView(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.md,
                            ),
                            children: [
                              TabChips(
                                labels: [
                                  tr('Бүгд'),
                                  tr('Уншаагүй'),
                                  tr('Ажлын санал'),
                                ],
                                selected: _tab,
                                onChanged: (i) => setState(() => _tab = i),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              FadeSwitcher(
                                child: all == null
                                    ? state.status == SubmitStatus.failure
                                          ? EmptyState(
                                              key: const ValueKey('error'),
                                              message: state.error!,
                                              onRetry: cubit.load,
                                            )
                                          : const Padding(
                                              key: ValueKey('loading'),
                                              padding: EdgeInsets.all(
                                                AppSpacing.xxxl,
                                              ),
                                              child: Center(
                                                child:
                                                    CircularProgressIndicator(),
                                              ),
                                            )
                                    : items.isEmpty
                                    ? EmptyState(
                                        key: ValueKey('empty-$_tab'),
                                        message: tr('Мэдэгдэл алга.'),
                                      )
                                    : Column(
                                        key: const ValueKey('list'),
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          for (final (title, group) in [
                                            (tr('ӨНӨӨДӨР'), today),
                                            (tr('ӨМНӨХ МЭДЭГДЭЛ'), earlier),
                                          ])
                                            if (group.isNotEmpty) ...[
                                              FadeSlideIn.staggered(
                                                key: ValueKey(title),
                                                index: index++,
                                                child: SectionTitle(title),
                                              ),
                                              const SizedBox(
                                                height: AppSpacing.md,
                                              ),
                                              for (final n in group)
                                                FadeSlideIn.staggered(
                                                  key: ValueKey(n.id),
                                                  index: index++,
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                          bottom: AppSpacing.md,
                                                        ),
                                                    child: Pressable(
                                                      child: _NotificationCard(
                                                        notification: n,
                                                        onTap: () => _open(n),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              const SizedBox(
                                                height: AppSpacing.xs,
                                              ),
                                            ],
                                          if (cubit.hasMore)
                                            const Padding(
                                              padding: EdgeInsets.all(
                                                AppSpacing.lg,
                                              ),
                                              child: Center(
                                                child:
                                                    CircularProgressIndicator(),
                                              ),
                                            ),
                                        ],
                                      ),
                              ),
                            ],
                          ),
                        ),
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

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  (String, Color) get _icon => switch (notification.kind) {
    final k when k.startsWith('interview_') => (
      AppAssets.notifSuitcase,
      AppColors.bgBrandBubble,
    ),
    'status_changed' => (AppAssets.notifEye, AppColors.bgWarningPrimary),
    _ => (AppAssets.notifCv, AppColors.bgSuccessPrimary),
  };

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final (icon, bg) = _icon;
    return Material(
      color: AppColors.bgPrimary,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.lg,
          ),
          child: Row(
            spacing: AppSpacing.lg,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  border: Border.all(color: Colors.white),
                  borderRadius: BorderRadius.circular(AppRadius.button),
                ),
                child: appSvg(icon, width: 24, height: 24),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    // Unread ones are bold; reading one eases it to regular.
                    AnimatedDefaultTextStyle(
                      duration: Motion.reduced(context)
                          ? Duration.zero
                          : Motion.slow,
                      curve: Motion.enter,
                      style: AppTextStyles.caption1.copyWith(
                        fontWeight: n.isRead
                            ? FontWeight.w400
                            : FontWeight.w700,
                      ),
                      child: Text(n.title),
                    ),
                    if (n.body.isNotEmpty)
                      Text(
                        n.body,
                        style: AppTextStyles.caption2.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    Text(
                      Fmt.isToday(n.createdAt)
                          ? Fmt.time(n.createdAt)
                          : Fmt.date(n.createdAt),
                      style: AppTextStyles.caption2,
                    ),
                  ],
                ),
              ),
              // The arrow sits in a 12px-padded button slot.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: cardArrow(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
