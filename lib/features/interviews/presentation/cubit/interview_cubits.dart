import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/interview_repository.dart';
import '../../domain/interview.dart';

/// The applicant's interviews. A refresh keeps the list on screen instead of
/// dropping back to a spinner.
class InterviewsCubit extends Cubit<SubmitState<List<Interview>>> {
  InterviewsCubit(this._repository) : super(const SubmitState());

  final InterviewRepository _repository;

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
      emit(
        SubmitState(
          status: SubmitStatus.failure,
          data: previous,
          error: ApiException.from(e).message,
        ),
      );
    }
  }
}

class InterviewDetailCubit extends SubmitCubit<Interview> {
  InterviewDetailCubit(this._repository, this.id);

  final InterviewRepository _repository;
  final int id;

  // Leaving the page mid-request closes the cubit; drop the late answer.
  @override
  void emit(SubmitState<Interview> state) {
    if (!isClosed) super.emit(state);
  }

  Future<void> load() => run(() => _repository.get(id));
}

/// Sends the answer; the data is the updated interview.
class InterviewAnswerCubit extends SubmitCubit<Interview> {
  InterviewAnswerCubit(this._repository);

  final InterviewRepository _repository;

  @override
  void emit(SubmitState<Interview> state) {
    if (!isClosed) super.emit(state);
  }

  Future<void> send(int id, InterviewAnswer answer, String note) =>
      run(() => _repository.respond(id, answer, note: note));
}
