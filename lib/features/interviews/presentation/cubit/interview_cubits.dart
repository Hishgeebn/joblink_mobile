import '../../../../core/bloc/submit_cubit.dart';
import '../../data/interview_repository.dart';
import '../../domain/interview.dart';

class InterviewsCubit extends SubmitCubit<List<Interview>> {
  InterviewsCubit(this._repository);

  final InterviewRepository _repository;

  Future<void> load() => run(_repository.mine);
}

class InterviewDetailCubit extends SubmitCubit<Interview> {
  InterviewDetailCubit(this._repository, this.id);

  final InterviewRepository _repository;
  final int id;

  Future<void> load() => run(() => _repository.get(id));
}

/// Sends the answer; the data is the updated interview.
class InterviewAnswerCubit extends SubmitCubit<Interview> {
  InterviewAnswerCubit(this._repository);

  final InterviewRepository _repository;

  Future<void> send(int id, InterviewAnswer answer, String note) =>
      run(() => _repository.respond(id, answer, note: note));
}
