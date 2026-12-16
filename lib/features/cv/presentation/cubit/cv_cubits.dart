import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/cv_repository.dart';
import '../../domain/cv_data.dart';

/// Loads the CV data (result screen).
class CvDataCubit extends SubmitCubit<CvData> {
  CvDataCubit(this._repository);

  final CvRepository _repository;

  Future<void> load() => run(_repository.load);
}

/// Uploads a CV file, then reloads the profile to show what it lacks.
class CvUploadCubit extends SubmitCubit<CvData> {
  CvUploadCubit(this._repository);

  final CvRepository _repository;

  /// The name of the last file sent.
  String? fileName;

  Future<void> upload({required String path, required String name}) {
    fileName = name;
    return run(() async {
      await _repository.uploadResume(path: path, fileName: name);
      return _repository.load();
    });
  }
}

/// The CV data and how many jobs are recommended for it ("CV ready").
class CvReadyCubit extends SubmitCubit<({CvData data, int jobs})> {
  CvReadyCubit(this._repository);

  final CvRepository _repository;

  Future<void> load() => run(() async {
    final (data, page) = await (
      _repository.load(),
      _repository.recommended(),
    ).wait;
    return (data: data, jobs: page.count);
  });
}

class RecommendedJobsState extends Equatable {
  const RecommendedJobsState({
    this.jobs = const [],
    this.page = 0,
    this.hasMore = true,
    this.loading = false,
    this.error,
  });

  final List<RecommendedJob> jobs;
  final int page;
  final bool hasMore;
  final bool loading;
  final String? error;

  @override
  List<Object?> get props => [jobs, page, hasMore, loading, error];
}

class RecommendedJobsCubit extends Cubit<RecommendedJobsState> {
  RecommendedJobsCubit(this._repository) : super(const RecommendedJobsState());

  final CvRepository _repository;

  Future<void> loadMore() async {
    if (state.loading || !state.hasMore) return;
    emit(
      RecommendedJobsState(jobs: state.jobs, page: state.page, loading: true),
    );
    try {
      final next = await _repository.recommended(page: state.page + 1);
      emit(
        RecommendedJobsState(
          jobs: [...state.jobs, ...next.jobs],
          page: state.page + 1,
          hasMore: next.hasMore,
        ),
      );
    } catch (e) {
      emit(
        RecommendedJobsState(
          jobs: state.jobs,
          page: state.page,
          hasMore: state.hasMore,
          error: ApiException.from(e).message,
        ),
      );
    }
  }
}
