import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/cv_chat.dart';
import '../cubit/cv_chat_cubit.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/cv_progress_header.dart';
import '../widgets/step_answers.dart';
import '../../../../core/l10n/tr.dart';

/// "AI туслах" chat that fills in the CV. [steps] limits it to some
/// questions (the missing ones); null asks all of them.
class CvChatPage extends StatelessWidget {
  const CvChatPage({super.key, this.steps});

  final List<CvStep>? steps;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CvChatCubit(getIt(), steps: steps)..start(),
      child: const _CvChatView(),
    );
  }
}

class _CvChatView extends StatefulWidget {
  const _CvChatView();

  @override
  State<_CvChatView> createState() => _CvChatViewState();
}

class _CvChatViewState extends State<_CvChatView> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CvChatCubit>();
    return Scaffold(
      body: Column(
        children: [
          AppBackBar(title: tr('Чатбот')),
          Expanded(
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.lg,
                ),
                child: BlocConsumer<CvChatCubit, CvChatState>(
                  listenWhen: (a, b) =>
                      a.messages.length != b.messages.length ||
                      a.error != b.error ||
                      a.done != b.done,
                  listener: (context, state) async {
                    _scrollToEnd();
                    if (state.error != null) context.showMessage(state.error!);
                    if (state.done) {
                      context.read<AuthCubit>().loadUser();
                      await Future<void>.delayed(
                        const Duration(milliseconds: 600),
                      );
                      if (context.mounted) {
                        context.pushReplacement(Routes.cvResult);
                      }
                    }
                  },
                  builder: (context, state) {
                    final name = state.data.firstName;
                    return Column(
                      spacing: AppSpacing.lgWide,
                      children: [
                        CvProgressHeader(step: state.stepNumber),
                        Expanded(
                          child: ListView(
                            controller: _scroll,
                            padding: const EdgeInsets.all(10),
                            children: [
                              for (final (i, message) in state.messages.indexed)
                                Padding(
                                  key: ValueKey(i),
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: ChatBubble(
                                    message: message,
                                    userName: name,
                                  ),
                                ),
                              if (_answerFor(state, cubit) case final answer?)
                                // Rises in just after its question bubble.
                                FadeSlideIn(
                                  key: ValueKey(state.step),
                                  delay: const Duration(milliseconds: 220),
                                  child: answer,
                                ),
                            ],
                          ),
                        ),
                        ChatInputBar(
                          enabled:
                              (state.step?.typed ?? false) && !state.saving,
                          hint: state.step == CvStep.skills
                              ? tr('Жишээ: Excel, Борлуулалт, Англи хэл')
                              : tr(
                                  'Туршлага, боловсрол, хийсэн зүйлээ бичнэ үү...',
                                ),
                          onPlus: () => context.push(Routes.cvUpload),
                          onSend: (text) => state.step == CvStep.name
                              ? cubit.answerName(text)
                              : cubit.answerSkills(text),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The card under the current question, for questions not typed.
  Widget? _answerFor(CvChatState state, CvChatCubit cubit) =>
      switch (state.step) {
        CvStep.contact => ContactAnswer(
          data: state.data,
          loading: state.saving,
          onSubmit: (phone, location) =>
              cubit.answerContact(phone: phone, location: location),
        ),
        CvStep.career => CareerAnswer(
          loading: state.saving,
          onSubmit: (direction, level) =>
              cubit.answerCareer(direction, level: level),
        ),
        CvStep.hasExperience => YesNoAnswer(
          onAnswer: cubit.answerHasExperience,
        ),
        CvStep.experience => ExperienceAnswer(
          loading: state.saving,
          onSubmit: cubit.answerExperience,
        ),
        CvStep.education => EducationAnswer(
          loading: state.saving,
          onSubmit: cubit.answerEducation,
        ),
        CvStep.skills => SkillsAnswer(
          loading: state.saving,
          onSubmit: (skills) => cubit.answerSkills(skills.join(', ')),
        ),
        _ => null,
      };
}
