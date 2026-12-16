import '../../../../core/bloc/submit_cubit.dart';
import '../../../jobs/data/jobs_repository.dart';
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
  CvReadyCubit(this._repository, this._jobs);

  final CvRepository _repository;
  final JobsRepository _jobs;

  Future<void> load() => run(() async {
    final (data, page) = await (_repository.load(), _jobs.recommended()).wait;
    return (data: data, jobs: page.count);
  });
}
