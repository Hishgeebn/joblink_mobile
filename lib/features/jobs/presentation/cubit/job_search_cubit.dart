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

  JobSearchState restart({String? query, JobFilters? filters, JobSort? sort}) =>
      JobSearchState(
        query: query ?? this.query,
        filters: filters ?? this.filters,
        sort: sort ?? this.sort,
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

  Future<void> search({String? query, JobFilters? filters, JobSort? sort}) {
    emit(state.restart(query: query, filters: filters, sort: sort));
    return loadMore();
  }

  Future<void> loadMore() async {
    if (state.loading || !state.hasMore) return;
    final asked = state;
    emit(state.copyWith(loading: true));
    try {
      final page = await _repository.search(
        query: asked.query,
        filters: asked.filters,
        sort: asked.sort,
        page: asked.page + 1,
      );
      if (state.query != asked.query ||
          state.filters != asked.filters ||
          state.sort != asked.sort) {
        return;
      }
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
      emit(state.copyWith(loading: false, error: ApiException.from(e).message));
    }
  }

  /// Bookmarks or forgets a job, at once in the list.
  Future<void> toggleSaved(int jobId) async {
    final hit = state.hits.firstWhere((h) => h.job.id == jobId);
    final saved = !hit.job.isSaved;
    _setSaved(jobId, saved);
    try {
      await _repository.setSaved(jobId, saved);
    } catch (_) {
      _setSaved(jobId, !saved);
    }
  }

  void _setSaved(int jobId, bool saved) => emit(
    state.copyWith(
      hits: [
        for (final h in state.hits)
          h.job.id == jobId ? h.withJob(h.job.withSaved(saved)) : h,
      ],
    ),
  );

  Future<int> countFor(JobFilters filters) async => (await _repository.search(
    query: state.query,
    filters: filters,
    sort: state.sort,
  )).count;
}
