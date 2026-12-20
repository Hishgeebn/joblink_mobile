import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../cv/domain/cv_chat.dart';
import '../../../cv/presentation/widgets/chat_bubble.dart';
import '../../../cv/presentation/widgets/chat_input_bar.dart';
import '../../../cv/presentation/widgets/cv_progress_header.dart';
import '../../domain/practice.dart';
import '../cubit/practice_cubit.dart';
import '../widgets/practice_widgets.dart';
import '../../../../core/l10n/tr.dart';

/// A practice interview as a chat with the AI coach: a question, the
/// seeker's typed answer, a short note on it, the next question… and the
/// result screen at the end. Starts a new one of [kind], or resumes [id].
class PracticePage extends StatelessWidget {
  const PracticePage({super.key, this.kind, this.id})
    : assert(kind != null || id != null);

  final PracticeKind? kind;
  final int? id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = PracticeCubit(getIt());
        id != null ? cubit.resume(id!) : cubit.start(kind!);
        return cubit;
      },
      child: _PracticeView(
        retry: (c) => id != null ? c.resume(id!) : c.start(kind!),
      ),
    );
  }
}

class _PracticeView extends StatefulWidget {
  const _PracticeView({required this.retry});

  final void Function(PracticeCubit) retry;

  @override
  State<_PracticeView> createState() => _PracticeViewState();
}

class _PracticeViewState extends State<_PracticeView> {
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

  Future<void> _confirmFinish(PracticeCubit cubit) async {
    final answered = cubit.state.session?.answeredCount ?? 0;
    if (answered == 0) {
      context.showMessage(
        tr('Дуусгахын өмнө дор хаяж нэг асуултад хариулна уу.'),
      );
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('Дадлагыг дуусгах уу?')),
        content: Text(
          tr('Хариулсан {0} асуултаар тань дүгнэлт гаргана.', [answered]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr('Үргэлжлүүлэх')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr('Дуусгах')),
          ),
        ],
      ),
    );
    if (ok ?? false) cubit.finish();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PracticeCubit>();
    final name = context.select((AuthCubit c) => c.state.user?.firstName ?? '');
    return BlocConsumer<PracticeCubit, PracticeState>(
      listenWhen: (a, b) =>
          a.session != b.session ||
          a.thinking != b.thinking ||
          a.pendingAnswer != b.pendingAnswer ||
          (b.error != null && a.error != b.error),
      listener: (context, state) async {
        _scrollToEnd();
        if (state.error != null && state.session != null) {
          context.showMessage(state.error!);
        }
        if (state.finished) {
          await Future<void>.delayed(const Duration(milliseconds: 500));
          if (context.mounted) {
            context.pushReplacement(Routes.practiceResult(state.session!.id));
          }
        }
      },
      builder: (context, state) {
        final session = state.session;
        final canFinish = session != null && !state.thinking && !state.finished;
        return Scaffold(
          body: Column(
            children: [
              AppBackBar(
                title: session?.kind.title ?? tr('AI ярилцлага'),
                trailing: canFinish
                    ? TextButton(
                        onPressed: () => _confirmFinish(cubit),
                        child: Text(
                          tr('Дуусгах'),
                          style: AppTextStyles.body2Bold.copyWith(
                            color: AppColors.textBrandHover,
                          ),
                        ),
                      )
                    : null,
              ),
              Expanded(
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: session == null && !state.thinking
                        ? _StartFailed(
                            message: state.error ?? '',
                            onRetry: () => widget.retry(cubit),
                          )
                        : Column(
                            spacing: AppSpacing.lgWide,
                            children: [
                              if (session != null)
                                CvProgressHeader(
                                  label: tr('ДАДЛАГА ЯРИЛЦЛАГА'),
                                  step: state.step,
                                  total: session.questionCount,
                                ),
                              Expanded(
                                child: ListView(
                                  controller: _scroll,
                                  padding: const EdgeInsets.all(10),
                                  children: [
                                    ..._messages(state, name),
                                    if (state.failedAnswer)
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton(
                                          onPressed: cubit.retryAnswer,
                                          child: Text(tr('Дахин илгээх')),
                                        ),
                                      ),
                                    if (state.thinking)
                                      TypingIndicator(
                                        caption: _thinkingCaption(state),
                                      ),
                                  ],
                                ),
                              ),
                              ChatInputBar(
                                enabled:
                                    session?.current != null &&
                                    !state.thinking &&
                                    !state.failedAnswer,
                                hint: tr('Хариултаа бичнэ үү...'),
                                maxLines: 5,
                                onSend: cubit.answer,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _thinkingCaption(PracticeState state) {
    if (state.session == null) {
      return tr(
        'Асуултуудыг бэлтгэж байна… Эхний удаад хэдэн секунд болж магадгүй.',
      );
    }
    if (state.pendingAnswer != null) return tr('Хариултыг тань үнэлж байна…');
    return tr('Дүгнэлт гаргаж байна…');
  }

  /// The conversation so far: each question, its answer and the note on it,
  /// then the open question (and the answer on its way).
  List<Widget> _messages(PracticeState state, String name) {
    final session = state.session;
    if (session == null) return const [];
    Widget bubble(ChatAuthor author, String text, String key) => Padding(
      key: ValueKey(key),
      padding: const EdgeInsets.only(bottom: 10),
      child: ChatBubble(message: ChatMessage(author, text), userName: name),
    );
    return [
      for (final turn in session.turns) ...[
        bubble(ChatAuthor.assistant, turn.question, 'q${turn.id}'),
        if (turn.answered) ...[
          bubble(ChatAuthor.user, turn.answer, 'a${turn.id}'),
          if (turn.feedback.isNotEmpty)
            Padding(
              key: ValueKey('f${turn.id}'),
              padding: const EdgeInsets.only(bottom: 10),
              child: AnswerFeedback(turn: turn),
            ),
        ],
      ],
      if (state.pendingAnswer case final text?)
        bubble(ChatAuthor.user, text, 'pending'),
    ];
  }
}

/// Starting failed (offline, the daily limit…): the reason and a retry.
class _StartFailed extends StatelessWidget {
  const _StartFailed({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: [
          Text(
            message,
            style: AppTextStyles.body2,
            textAlign: TextAlign.center,
          ),
          TextButton(onPressed: onRetry, child: Text(tr('Дахин оролдох'))),
        ],
      ),
    );
  }
}
