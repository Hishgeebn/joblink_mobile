import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/job_listing_card.dart';
import '../../../../shared/widgets/tab_chips.dart';
import '../../domain/app_notification.dart';
import '../cubit/notifications_cubit.dart';

/// "Мэдэгдэл": today's and earlier notifications, filterable.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key, this.showBack = false});

  /// A tab of the main shell has no back arrow.
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NotificationsCubit(getIt())..load(),
      child: _NotificationsView(showBack: showBack),
    );
  }
}

class _NotificationsView extends StatefulWidget {
  const _NotificationsView({required this.showBack});

  final bool showBack;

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
      context.push(Routes.applications);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBackBar(
            title: 'Мэдэгдэл',
            onBack: widget.showBack ? null : () {},
            showBack: widget.showBack,
          ),
          Expanded(
            child:
                BlocBuilder<
                  NotificationsCubit,
                  SubmitState<List<AppNotification>>
                >(
                  builder: (context, state) {
                    final all = state.data;
                    final items = all?.where(_shown).toList() ?? const [];
                    final today = items
                        .where((n) => Fmt.isToday(n.createdAt))
                        .toList();
                    final earlier = items
                        .where((n) => !Fmt.isToday(n.createdAt))
                        .toList();
                    return RefreshIndicator(
                      onRefresh: context.read<NotificationsCubit>().load,
                      child: ListView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                        children: [
                          TabChips(
                            labels: const ['Бүгд', 'Уншаагүй', 'Ажлын санал'],
                            selected: _tab,
                            onChanged: (i) => setState(() => _tab = i),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          if (state.status == SubmitStatus.failure)
                            EmptyState(
                              message: state.error!,
                              onRetry: context.read<NotificationsCubit>().load,
                            )
                          else if (all == null)
                            const Padding(
                              padding: EdgeInsets.all(AppSpacing.xxxl),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else if (items.isEmpty)
                            const EmptyState(message: 'Мэдэгдэл алга.')
                          else ...[
                            for (final (title, group) in [
                              ('ӨНӨӨДӨР', today),
                              ('ӨМНӨХ МЭДЭГДЭЛ', earlier),
                            ])
                              if (group.isNotEmpty) ...[
                                SectionTitle(title),
                                const SizedBox(height: AppSpacing.md),
                                for (final n in group) ...[
                                  _NotificationCard(
                                    notification: n,
                                    onTap: () => _open(n),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                ],
                                const SizedBox(height: AppSpacing.xs),
                              ],
                          ],
                        ],
                      ),
                    );
                  },
                ),
          ),
        ],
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
                child: SvgPicture.asset(icon, width: 24, height: 24),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      n.title,
                      style: AppTextStyles.caption1.copyWith(
                        fontWeight: n.isRead
                            ? FontWeight.w400
                            : FontWeight.w700,
                      ),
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
              cardArrow(),
            ],
          ),
        ),
      ),
    );
  }
}
