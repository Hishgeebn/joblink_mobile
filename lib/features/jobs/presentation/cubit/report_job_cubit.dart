import '../../../../core/bloc/submit_cubit.dart';
import '../../data/jobs_repository.dart';

/// Sends a job seeker's report about a job ad ("Зарын талаар мэдэгдэх").
class ReportJobCubit extends SubmitCubit<void> {
  ReportJobCubit(this._repository, this.jobId);

  final JobsRepository _repository;
  final int jobId;

  Future<void> submit({required String reason, String comment = ''}) =>
      run(() => _repository.report(jobId, reason: reason, comment: comment));
}
