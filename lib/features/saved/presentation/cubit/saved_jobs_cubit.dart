import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/network/api_exception.dart';
import '../../../jobs/data/jobs_repository.dart';
import '../../../jobs/domain/job.dart';

/// All the job seeker's saved jobs (a short list, loaded in full).
class SavedJobsCubit extends Cubit<SubmitState<List<Job>>> {
  SavedJobsCubit(this._repository) : super(const SubmitState());

  final JobsRepository _repository;

  Future<void> load() async {
    emit(SubmitState(status: SubmitStatus.loading, data: state.data));
    try {
      final jobs = <Job>[];
      var page = 1;
      while (true) {
        final p = await _repository.saved(page: page++);
        jobs.addAll(p.items);
        if (!p.hasMore) break;
      }
      emit(SubmitState(status: SubmitStatus.success, data: jobs));
    } catch (e) {
      emit(
        SubmitState(
          status: SubmitStatus.failure,
          data: state.data,
          error: ApiException.from(e).message,
        ),
      );
    }
  }

  /// Takes it off the list at once; puts it back if the request fails.
  Future<void> unsave(Job job) async {
    final before = state.data ?? const [];
    emit(
      SubmitState(
        status: SubmitStatus.success,
        data: [
          for (final j in before)
            if (j.id != job.id) j,
        ],
      ),
    );
    try {
      await _repository.setSaved(job.id, false);
    } catch (_) {
      emit(SubmitState(status: SubmitStatus.success, data: before));
    }
  }
}
