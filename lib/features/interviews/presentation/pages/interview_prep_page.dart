import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../domain/practice.dart';
import '../cubit/practice_cubit.dart';
import '../widgets/practice_widgets.dart';
import '../../../../core/l10n/tr.dart';

/// "AI ярилцлагын бэлтгэл": pick a kind of practice interview and start it;
/// earlier practices are listed underneath.
class InterviewPrepPage extends StatelessWidget {
  const InterviewPrepPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PracticeHistoryCubit(getIt())..load(),
      child: const _PrepView(),
    );
  }
}

class _PrepView extends StatefulWidget {
  const _PrepView();

  @override
  State<_PrepView> createState() => _PrepViewState();
}

class _PrepViewState extends State<_PrepView> {
  PracticeKind? _kind;

  Future<void> _open(String route) async {
    final history = context.read<PracticeHistoryCubit>();
    await context.push(route);
    if (!history.isClosed) history.load();
  }

  void _start() {
    final kind = _kind;
    if (kind == null) {
      context.showMessage(tr('Ярилцлагын төрлөө сонгоно уу.'));
      return;
    }
    _open(Routes.practiceStart(kind));
  }

  @override
  Widget build(BuildContext context) {
    final onCoach = AppColors.isDark ? Colors.white : const Color(0xFF171717);
    final divider = Divider(height: 1, color: AppColors.borderPrimary);
    return Scaffold(
      body: Column(
        children: [
          AppBackBar(title: tr('AI ярилцлагын бэлтгэл')),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              children: [
                FadeSlideIn(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.lg,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgPrimary,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 10,
                      children: [
                        Text(
                          tr('Ярилцлагадаа амжилттай бэлдээрэй.'),
                          style: AppTextStyles.body1Bold,
                        ),
                        Text(
                          tr(
                            'AI туслахтай бодит ярилцлага хийж, өөртөө итгэлтэй болоорой.',
                          ),
                          style: AppTextStyles.caption2.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                        divider,
                        Container(
                          constraints: const BoxConstraints(minHeight: 110),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.lg,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.strokeSecondary,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: AppSpacing.sm,
                            children: [
                              Text(
                                'AI Interview Coach',
                                style: AppTextStyles.caption1Bold.copyWith(
                                  color: onCoach,
                                ),
                              ),
                              Text(
                                tr(
                                  'Таны сонгосон ажлын байрны шаардлагад тохируулан ярилцлагыг бэлтгэнэ.',
                                ),
                                style: AppTextStyles.caption2.copyWith(
                                  color: onCoach,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.btnPrimary,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.sm,
                                  ),
                                ),
                                child: Text(
                                  'AI Powered',
                                  style: AppTextStyles.caption2Medium.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        divider,
                        Text(
                          tr('Ярилцлагын төрлөө сонгоно уу'),
                          style: AppTextStyles.body2Bold,
                        ),
                        for (final (i, kind) in PracticeKind.values.indexed)
                          FadeSlideIn.staggered(
                            index: i + 1,
                            child: Padding(
                              padding: EdgeInsets.only(
                                bottom: i < PracticeKind.values.length - 1
                                    ? 2
                                    : 0,
                              ),
                              child: _KindCard(
                                kind: kind,
                                selected: _kind == kind,
                                onTap: () => setState(() => _kind = kind),
                              ),
                            ),
                          ),
                        AppButton(
                          label: tr('Ярилцлага Эхлүүлэх'),
                          bold: true,
                          trailingIcon: AppAssets.arrowRightWhite,
                          onPressed: _start,
                        ),
                      ],
                    ),
                  ),
                ),
                _History(
                  onOpen: (session) => _open(
                    session.finished
                        ? Routes.practiceResult(session.id)
                        : Routes.practiceResume(session.id),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A kind of practice: title, caption and an arrow ("option of cv result").
class _KindCard extends StatelessWidget {
  const _KindCard({
    required this.kind,
    required this.selected,
    required this.onTap,
  });

  final PracticeKind kind;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.lg);
    return Pressable(
      child: AnimatedContainer(
        duration: Motion.reduced(context) ? Duration.zero : Motion.fast,
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: selected ? AppColors.strokePrimary : AppColors.borderPrimary,
          ),
        ),
        child: Material(
          color: AppColors.bgPrimary,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.lg,
              ),
              child: Row(
                spacing: AppSpacing.md,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.sm,
                      children: [
                        Text(
                          kind.title,
                          style: AppTextStyles.body2Bold.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                        Text(
                          kind.caption,
                          style: AppTextStyles.caption1Medium.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: appSvg(
                      AppAssets.arrowRightGrey,
                      width: 20,
                      height: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Өмнөх дадлагууд": the latest practices; nothing until there is one.
class _History extends StatelessWidget {
  const _History({required this.onOpen});

  final ValueChanged<PracticeSession> onOpen;

  @override
  Widget build(BuildContext context) {
    final sessions =
        context.select((PracticeHistoryCubit c) => c.state.data) ??
        const <PracticeSession>[];
    return AnimatedSize(
      duration: Motion.medium,
      curve: Motion.enter,
      alignment: Alignment.topCenter,
      child: sessions.isEmpty
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: AppSpacing.lgWide),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sm,
                children: [
                  Text(tr('Өмнөх дадлагууд'), style: AppTextStyles.body2Bold),
                  for (final (i, session) in sessions.indexed)
                    FadeSlideIn.staggered(
                      index: i,
                      child: PracticeHistoryTile(
                        session: session,
                        onTap: () => onOpen(session),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
