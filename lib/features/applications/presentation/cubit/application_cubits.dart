import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/network/api_exception.dart';
import '../../../jobs/data/jobs_repository.dart';
import '../../../jobs/domain/job.dart';
import '../../data/application_repository.dart';
import '../../domain/application.dart';

typedef ApplicationList = ({List<Application> items, int count});

/// The job seeker's applications. A refresh keeps the list on screen (and
/// open cards open) instead of dropping back to a spinner.
class ApplicationsCubit extends Cubit<SubmitState<ApplicationList>> {
  ApplicationsCubit(this._repository) : super(const SubmitState());

  final ApplicationRepository _repository;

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

/// An application with its job (place, work type) and the company's
/// contacts. The last two are extras: a closed job or a missing company
/// leaves them null rather than failing the page.
typedef ApplicationDetail = ({
  Application application,
  Job? job,
  CompanyProfile? company,
});

class ApplicationDetailCubit extends SubmitCubit<ApplicationDetail> {
  ApplicationDetailCubit(this._applications, this._jobs, this.id);

  final ApplicationRepository _applications;
  final JobsRepository _jobs;
  final int id;

  // Leaving the page mid-request closes the cubit; drop the late answer.
  @override
  void emit(SubmitState<ApplicationDetail> state) {
    if (!isClosed) super.emit(state);
  }

  Future<void> load() => run(() async {
    final application = await _applications.get(id);
    Future<T?> optional<T>(Future<T> Function() f) async {
      try {
        return await f();
      } catch (_) {
        return null;
      }
    }

    final slug = application.company.slug;
    final (job, company) = await (
      application.jobId == 0
          ? Future<Job?>.value()
          : optional(() => _jobs.job(application.jobId)),
      slug.isEmpty
          ? Future<CompanyProfile?>.value()
          : optional(() => _jobs.company(slug)),
    ).wait;
    return (application: application, job: job, company: company);
  });
}
