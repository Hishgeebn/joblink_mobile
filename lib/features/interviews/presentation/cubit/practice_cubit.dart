import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/practice_repository.dart';
import '../../domain/practice.dart';

class PracticeState extends Equatable {
  const PracticeState({
    this.session,
    this.thinking = false,
    this.pendingAnswer,
    this.failedAnswer = false,
    this.error,
  });

  /// Null until the first question arrives.
  final PracticeSession? session;

  /// Waiting for the coach (starting, reviewing an answer or finishing).
  final bool thinking;

  /// The answer just sent, shown as a bubble until the reply includes it.
  final String? pendingAnswer;

  /// [pendingAnswer] didn't reach the server: it can be sent again.
  final bool failedAnswer;
  final String? error;

  bool get finished => session?.finished ?? false;

  /// "2/5": the question being asked (or the last one once finished).
  int get step {
    final s = session;
    if (s == null) return 0;
    return s.current?.number ?? s.answeredCount;
  }

  PracticeState copyWith({
    PracticeSession? session,
    bool? thinking,
    String? Function()? pendingAnswer,
    bool? failedAnswer,
    String? Function()? error,
  }) => PracticeState(
    session: session ?? this.session,
    thinking: thinking ?? this.thinking,
    pendingAnswer: pendingAnswer != null ? pendingAnswer() : this.pendingAnswer,
    failedAnswer: failedAnswer ?? this.failedAnswer,
    error: error != null ? error() : this.error,
  );

  @override
  List<Object?> get props => [
    session,
    thinking,
    pendingAnswer,
    failedAnswer,
    error,
  ];
}

/// One practice interview: start (or resume) it, answer question by question,
/// finish early if wanted.
class PracticeCubit extends Cubit<PracticeState> {
  PracticeCubit(this._repository) : super(const PracticeState());

  final PracticeRepository _repository;

  // Leaving the screen mid-request closes the cubit; drop the late reply.
  @override
  void emit(PracticeState state) {
    if (!isClosed) super.emit(state);
  }

  Future<void> start(PracticeKind kind, {int? jobId}) =>
      _load(() => _repository.start(kind, jobId: jobId));

  Future<void> resume(int id) => _load(() => _repository.get(id));

  Future<void> _load(Future<PracticeSession> Function() request) async {
    emit(const PracticeState(thinking: true));
    try {
      emit(PracticeState(session: await request()));
    } catch (e) {
      emit(PracticeState(error: ApiException.from(e).message));
    }
  }

  Future<void> answer(String text) async {
    final session = state.session;
    if (session == null || session.current == null || state.thinking) return;
    emit(
      state.copyWith(
        thinking: true,
        pendingAnswer: () => text,
        failedAnswer: false,
        error: () => null,
      ),
    );
    try {
      final next = await _repository.answer(session.id, text);
      emit(PracticeState(session: next));
    } on Object catch (e) {
      final error = ApiException.from(e);
      // 409: answered already (a double tap, another device): show what the
      // server has instead of offering to send it again.
      if (error.statusCode == 409) {
        await _refresh(session.id, error.message);
        return;
      }
      emit(
        state.copyWith(
          thinking: false,
          failedAnswer: true,
          error: () => error.message,
        ),
      );
    }
  }

  Future<void> retryAnswer() async {
    final text = state.pendingAnswer;
    if (text != null) await answer(text);
  }

  /// End now and get the overall result.
  Future<void> finish() async {
    final session = state.session;
    if (session == null || state.thinking) return;
    emit(state.copyWith(thinking: true, error: () => null));
    try {
      emit(PracticeState(session: await _repository.finish(session.id)));
    } catch (e) {
      emit(
        state.copyWith(
          thinking: false,
          error: () => ApiException.from(e).message,
        ),
      );
    }
  }

  Future<void> _refresh(int id, String message) async {
    try {
      emit(PracticeState(session: await _repository.get(id), error: message));
    } catch (_) {
      emit(state.copyWith(thinking: false, error: () => message));
    }
  }
}

/// The practice list on the prep page. A reload (coming back from a
/// practice) keeps the list on screen.
class PracticeHistoryCubit extends Cubit<SubmitState<List<PracticeSession>>> {
  PracticeHistoryCubit(this._repository) : super(const SubmitState());

  final PracticeRepository _repository;

  Future<void> load() async {
    if (state.isLoading) return;
    final previous = state.data;
    emit(SubmitState(status: SubmitStatus.loading, data: previous));
    try {
      final data = await _repository.mine();
      if (isClosed) return;
      emit(SubmitState(status: SubmitStatus.success, data: data));
    } catch (e) {
      if (isClosed) return;
      // Only a side list: keep what was there, without an error banner.
      emit(SubmitState(status: SubmitStatus.failure, data: previous));
    }
  }
}

/// One finished practice for the result screen.
class PracticeResultCubit extends SubmitCubit<PracticeSession> {
  PracticeResultCubit(this._repository, this.id);

  final PracticeRepository _repository;
  final int id;

  @override
  void emit(SubmitState<PracticeSession> state) {
    if (!isClosed) super.emit(state);
  }

  Future<void> load() => run(() => _repository.get(id));
}
