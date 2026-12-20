import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/job_listing_card.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../../../shared/widgets/tab_chips.dart';
import '../../domain/interview.dart';
import '../cubit/interview_cubits.dart';
import '../widgets/interview_tag.dart';
import '../../../../core/l10n/tr.dart';
import '../../../../core/l10n/app_language.dart';

/// "Ярилцлагын урилга": the applicant's interviews.
class InvitationsPage extends StatelessWidget {
  const InvitationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // A new language: a new cubit, so the content loads again, translated.
      key: ValueKey(AppLanguage.current),
      create: (_) => InterviewsCubit(getIt())..load(),
      child: const _InvitationsView(),
    );
  }
}

class _InvitationsView extends StatefulWidget {
  const _InvitationsView();

  @override
  State<_InvitationsView> createState() => _InvitationsViewState();
}

class _InvitationsViewState extends State<_InvitationsView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<InterviewsCubit>();
    return Scaffold(
      body: Column(
        children: [
          AppBackBar(title: tr('Ярилцлагын урилга')),
          Expanded(
            child: BlocConsumer<InterviewsCubit, SubmitState<List<Interview>>>(
              // A failed refresh keeps the list; say why in a snackbar.
              listenWhen: (_, s) =>
                  s.status == SubmitStatus.failure && s.data != null,
              listener: (context, state) => context.showMessage(state.error!),
              builder: (context, state) {
                final all = state.data;
                final shown = (all ?? const <Interview>[])
                    .where(
                      (i) => switch (_tab) {
                        1 => i.isNew,
                        2 => i.answer == InterviewAnswer.accepted,
                        _ => true,
                      },
                    )
                    .toList();
                final Widget body;
                if (all == null && state.status == SubmitStatus.failure) {
                  body = EmptyState(
                    key: const ValueKey('error'),
                    message: state.error!,
                    onRetry: cubit.load,
                  );
                } else if (all == null) {
                  body = const Padding(
                    key: ValueKey('loading'),
                    padding: EdgeInsets.all(AppSpacing.xxxl),
                    child: Center(child: CircularProgressIndicator()),
                  );
                } else if (shown.isEmpty) {
                  body = EmptyState(
                    key: ValueKey('empty$_tab'),
                    message: tr('Ярилцлагын урилга алга.'),
                  );
                } else {
                  body = Column(
                    key: ValueKey('list$_tab'),
                    spacing: AppSpacing.md,
                    children: [
                      for (final (n, i) in shown.indexed)
                        FadeSlideIn.staggered(
                          key: ValueKey(i.id),
                          index: n,
                          child: JobListingCard(
                            title: i.jobTitle,
                            company: i.company.name,
                            logo: i.company.logo,
                            // The job's place and work type, then the
                            // interview's date and time (the key fact).
                            meta: [
                              (AppAssets.pinSm, i.job?.place ?? ''),
                              (
                                AppAssets.suitcaseCheckSm,
                                i.job?.workloadLabel ?? '',
                              ),
                              (
                                AppAssets.clockSm,
                                '${Fmt.date(i.scheduledAt)} · ${Fmt.time(i.scheduledAt)}',
                              ),
                            ],
                            highlight: i.job?.salary ?? '',
                            tag: InterviewTag(interview: i),
                            time: i.createdAt == null
                                ? ''
                                : Fmt.ago(i.createdAt!),
                            buttonLabel: tr('Урилга харах'),
                            onPressed: () async {
                              await context.push(Routes.invitation(i.id));
                              // The answer changes its tag and the count.
                              if (!cubit.isClosed) cubit.load();
                            },
                          ),
                        ),
                    ],
                  );
                }
                return RefreshIndicator(
                  onRefresh: cubit.load,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    children: [
                      CountCard(
                        value: tr('{0} урилга', [
                          all?.where((i) => i.isNew).length ?? '–',
                        ]),
                        caption: tr('Танд ирсэн ярилцлагын урилгууд'),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TabChips(
                        labels: [tr('Бүгд'), tr('Шинэ'), tr('Зөвшөөрсөн')],
                        selected: _tab,
                        onChanged: (i) => setState(() => _tab = i),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      FadeSwitcher(child: body),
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
