import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/jobs_repository.dart';
import '../../domain/job.dart';
import '../../domain/job_filters.dart';

class RecommendedState extends Equatable {
  const RecommendedState({
    this.filters = const JobFilters(),
    this.jobs = const [],
    this.count,
    this.page = 0,
    this.hasMore = true,
    this.loading = false,
    this.error,
  });

  final JobFilters filters;
  final List<MatchedJob> jobs;
  final int? count;
  final int page;
  final bool hasMore;
  final bool loading;
  final String? error;

  RecommendedState copyWith({
    List<MatchedJob>? jobs,
    int? count,
    int? page,
    bool? hasMore,
    bool? loading,
    String? error,
  }) => RecommendedState(
    filters: filters,
    jobs: jobs ?? this.jobs,
    count: count ?? this.count,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loading: loading ?? this.loading,
    error: error,
  );

  @override
  List<Object?> get props => [
    filters,
    jobs,
    count,
    page,
    hasMore,
    loading,
    error,
  ];
}

class RecommendedCubit extends Cubit<RecommendedState> {
  RecommendedCubit(this._repository) : super(const RecommendedState());

  final JobsRepository _repository;

  /// Bumped by every fresh start, so a page that was still on its way from
  /// before (a refresh with the same filters, or new filters) is dropped
  /// instead of being added to the new list twice.
  int _generation = 0;

  Future<void> applyFilters(JobFilters filters) async {
    _generation++;
    emit(RecommendedState(filters: filters));
    await loadMore();
  }

  Future<void> loadMore() async {
    if (state.loading || !state.hasMore) return;
    final generation = _generation;
    emit(state.copyWith(loading: true));
    try {
      final page = await _repository.recommended(
        filters: state.filters,
        page: state.page + 1,
      );
      if (isClosed || generation != _generation) return;
      emit(
        state.copyWith(
          jobs: [...state.jobs, ...page.items],
          count: page.count,
          page: state.page + 1,
          hasMore: page.hasMore,
          loading: false,
        ),
      );
    } catch (e) {
      if (isClosed || generation != _generation) return;
      emit(state.copyWith(loading: false, error: ApiException.from(e).message));
    }
  }

  final _saving = <int>{};

  /// The card's bookmark: flips at once, and back if the API says no.
  Future<void> toggleSaved(int jobId) async {
    if (_saving.contains(jobId)) return;
    final match = state.jobs.where((m) => m.job.id == jobId).firstOrNull;
    if (match == null) return;
    final saved = !match.job.isSaved;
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

  void _setSaved(int jobId, bool saved) => emit(
    state.copyWith(
      jobs: [
        for (final m in state.jobs)
          m.job.id == jobId
              ? MatchedJob(
                  job: m.job.withSaved(saved),
                  score: m.score,
                  summary: m.summary,
                )
              : m,
      ],
    ),
  );

  /// How many jobs [filters] would show, for the sheet's button.
  Future<int> countFor(JobFilters filters) async =>
      (await _repository.recommended(filters: filters)).count;
}
