import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/jobs_repository.dart';
import '../../domain/job_filters.dart';

class JobSearchState extends Equatable {
  const JobSearchState({
    this.query = '',
    this.filters = const JobFilters(),
    this.sort = JobSort.match,
    this.hits = const [],
    this.count,
    this.page = 0,
    this.hasMore = true,
    this.loading = false,
    this.error,
  });

  final String query;
  final JobFilters filters;
  final JobSort sort;
  final List<JobHit> hits;
  final int? count;
  final int page;
  final bool hasMore;
  final bool loading;
  final String? error;

  /// A fresh first page. Keeps the last count so the header doesn't blank
  /// while the new one loads.
  JobSearchState restart({String? query, JobFilters? filters, JobSort? sort}) =>
      JobSearchState(
        query: query ?? this.query,
        filters: filters ?? this.filters,
        sort: sort ?? this.sort,
        count: count,
      );

  JobSearchState copyWith({
    List<JobHit>? hits,
    int? count,
    int? page,
    bool? hasMore,
    bool? loading,
    String? error,
  }) => JobSearchState(
    query: query,
    filters: filters,
    sort: sort,
    hits: hits ?? this.hits,
    count: count ?? this.count,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loading: loading ?? this.loading,
    error: error,
  );

  @override
  List<Object?> get props => [
    query,
    filters,
    sort,
    hits,
    count,
    page,
    hasMore,
    loading,
    error,
  ];
}

class JobSearchCubit extends Cubit<JobSearchState> {
  JobSearchCubit(this._repository) : super(const JobSearchState());

  final JobsRepository _repository;

  /// Bumped on every restart, so a page asked for before it is dropped even
  /// when the query is the same (a refresh while a later page was loading).
  int _generation = 0;

  /// Jobs whose bookmark request is still out; taps on them wait.
  final _saving = <int>{};

  Future<void> search({String? query, JobFilters? filters, JobSort? sort}) {
    _generation++;
    emit(state.restart(query: query, filters: filters, sort: sort));
    return loadMore();
  }

  /// The next page. After a failed page it waits for [retry], so scrolling
  /// doesn't hammer a failing server.
  Future<void> loadMore() async {
    if (state.loading || !state.hasMore || state.error != null) return;
    final generation = _generation;
    final asked = state;
    emit(state.copyWith(loading: true));
    try {
      final page = await _repository.search(
        query: asked.query,
        filters: asked.filters,
        sort: asked.sort,
        page: asked.page + 1,
      );
      if (isClosed || generation != _generation) return;
      emit(
        state.copyWith(
          hits: [...state.hits, ...page.items],
          count: page.count,
          page: asked.page + 1,
          hasMore: page.hasMore,
          loading: false,
        ),
      );
    } catch (e) {
      if (isClosed || generation != _generation) return;
      emit(state.copyWith(loading: false, error: ApiException.from(e).message));
    }
  }

  /// Tries the failed page again (the whole search if nothing loaded yet).
  Future<void> retry() {
    if (state.hits.isEmpty) return search();
    emit(state.copyWith());
    return loadMore();
  }

  /// Bookmarks or forgets a job, at once in the list.
  Future<void> toggleSaved(int jobId) async {
    if (_saving.contains(jobId)) return;
    final hit = state.hits.where((h) => h.job.id == jobId).firstOrNull;
    if (hit == null) return;
    final saved = !hit.job.isSaved;
    _saving.add(jobId);
    _setSaved(jobId, saved);
    try {
      await _repository.setSaved(jobId, saved);
    } catch (_) {
      if (!isClosed) _setSaved(jobId, !saved);
    } finally {
      _saving.remove(jobId);
    }
  }

  /// After the job's page closes: picks up a changed bookmark, and drops the
  /// job from the fit-sorted list once applied to (the recommendations leave
  /// applied jobs out). Keeps the rest of the list and the scroll.
  Future<void> refreshJob(int jobId) async {
    try {
      final byFit = state.sort == JobSort.match;
      final (job, applied) = await (
        _repository.job(jobId),
        byFit ? _repository.appliedJobIds() : Future.value(const <int>{}),
      ).wait;
      if (isClosed) return;
      if (byFit && applied.contains(jobId)) {
        final before = state.hits.length;
        final hits = [
          for (final h in state.hits)
            if (h.job.id != jobId) h,
        ];
        final count = state.count;
        emit(
          state.copyWith(
            hits: hits,
            count: count == null ? null : count - (before - hits.length),
          ),
        );
      } else {
        _setSaved(jobId, job.isSaved);
      }
    } catch (_) {
      // Best effort: the list stays as it was.
    }
  }

  void _setSaved(int jobId, bool saved) => emit(
    state.copyWith(
      hits: [
        for (final h in state.hits)
          h.job.id == jobId && h.job.isSaved != saved
              ? h.withJob(h.job.withSaved(saved))
              : h,
      ],
    ),
  );

  Future<int> countFor(JobFilters filters) async => (await _repository.search(
    query: state.query,
    filters: filters,
    sort: state.sort,
  )).count;
}
