import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/network/api_exception.dart';
import '../../../jobs/data/jobs_repository.dart';
import '../../../jobs/domain/job.dart';

/// All the job seeker's saved jobs (a short list, loaded in full).
class SavedJobsCubit extends Cubit<SubmitState<List<Job>>> {
  SavedJobsCubit(this._repository) : super(const SubmitState());

  final JobsRepository _repository;

  /// (Re)loads the list, keeping what is shown meanwhile. A call while one is
  /// already running is dropped (a pull to refresh as the tab comes back).
  Future<void> load() async {
    if (state.isLoading) return;
    emit(SubmitState(status: SubmitStatus.loading, data: state.data));
    try {
      final jobs = <Job>[];
      var page = 1;
      while (true) {
        final p = await _repository.saved(page: page++);
        jobs.addAll(p.items);
        if (!p.hasMore) break;
      }
      if (isClosed) return;
      emit(SubmitState(status: SubmitStatus.success, data: jobs));
    } catch (e) {
      if (isClosed) return;
      emit(
        SubmitState(
          status: SubmitStatus.failure,
          data: state.data,
          error: ApiException.from(e).message,
        ),
      );
    }
  }

  /// Takes it off the list at once; puts it back where it was if the request
  /// fails, with the error for the page to show.
  Future<void> unsave(Job job) async {
    final before = state.data ?? const <Job>[];
    final index = before.indexWhere((j) => j.id == job.id);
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
    } catch (e) {
      if (isClosed) return;
      final now = [...?state.data];
      if (index >= 0 && !now.any((j) => j.id == job.id)) {
        now.insert(index.clamp(0, now.length), job);
      }
      emit(
        SubmitState(
          status: SubmitStatus.failure,
          data: now,
          error: ApiException.from(e).message,
        ),
      );
    }
  }
}
