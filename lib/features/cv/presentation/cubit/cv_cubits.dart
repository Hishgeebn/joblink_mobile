import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/network/api_exception.dart';
import '../../../jobs/data/jobs_repository.dart';
import '../../data/cv_repository.dart';
import '../../domain/cv_analysis.dart';
import '../../domain/cv_data.dart';
import '../../../../core/l10n/tr.dart';

/// Loads the CV data (result screen).
class CvDataCubit extends SubmitCubit<CvData> {
  CvDataCubit(this._repository);

  final CvRepository _repository;

  Future<void> load() => run(_repository.load);
}

enum CvUploadPhase { idle, uploading, analyzing, done }

class CvUploadState extends Equatable {
  const CvUploadState({
    this.phase = CvUploadPhase.idle,
    this.data,
    this.analysis,
    this.error,
    this.analysisError,
  });

  final CvUploadPhase phase;

  /// The profile after the upload (null until the file is saved).
  final CvData? data;
  final CvAnalysis? analysis;

  /// Why the upload failed (shown once as a message).
  final String? error;

  /// Why the analysis request failed (network, daily limit): the file is
  /// saved, and the screen offers to try again.
  final String? analysisError;

  bool get isBusy =>
      phase == CvUploadPhase.uploading || phase == CvUploadPhase.analyzing;

  @override
  List<Object?> get props => [phase, data, analysis, error, analysisError];
}

/// Uploads a CV file, then has the AI analyse it ("AI ANALYSIS"), and
/// reloads the profile to show what it lacks.
class CvUploadCubit extends Cubit<CvUploadState> {
  CvUploadCubit(this._repository) : super(const CvUploadState());

  final CvRepository _repository;

  /// The name of the last file sent.
  String? fileName;

  Future<void> upload(XFile file) async {
    if (state.isBusy) return;
    fileName = file.name;
    emit(const CvUploadState(phase: CvUploadPhase.uploading));
    try {
      await _repository.uploadResume(file);
    } catch (e) {
      if (isClosed) return;
      emit(CvUploadState(error: ApiException.from(e).message));
      return;
    }
    await analyze();
  }

  /// Runs (or re-runs) the analysis of the saved file.
  Future<void> analyze() async {
    if (isClosed) return;
    emit(CvUploadState(phase: CvUploadPhase.analyzing, data: state.data));
    CvAnalysis? analysis;
    String? analysisError;
    try {
      analysis = await _repository.analyze();
    } catch (e) {
      analysisError = ApiException.from(e).message;
    }
    CvData? data = state.data;
    try {
      data = await _repository.load();
    } catch (_) {
      // The analysis is what matters here; the checklist can wait.
    }
    if (isClosed) return;
    emit(
      CvUploadState(
        phase: CvUploadPhase.done,
        data: data ?? const CvData(),
        analysis: analysis,
        analysisError: analysisError,
      ),
    );
  }
}

class CvResultState extends Equatable {
  const CvResultState({
    this.loading = true,
    this.data,
    this.analysis,
    this.error,
    this.analyzing = false,
    this.applying = false,
    this.message,
  });

  final bool loading;
  final CvData? data;

  /// Null when the current file was never analysed (or there's no file).
  final CvAnalysis? analysis;

  /// Loading failed.
  final String? error;
  final bool analyzing;
  final bool applying;

  /// A one-off note for a snackbar (e.g. a failed re-run).
  final String? message;

  CvResultState copyWith({
    bool? loading,
    CvData? data,
    CvAnalysis? analysis,
    String? error,
    bool? analyzing,
    bool? applying,
    String? message,
  }) => CvResultState(
    loading: loading ?? this.loading,
    data: data ?? this.data,
    analysis: analysis ?? this.analysis,
    error: error,
    analyzing: analyzing ?? this.analyzing,
    applying: applying ?? this.applying,
    message: message,
  );

  @override
  List<Object?> get props => [
    loading,
    data,
    analysis,
    error,
    analyzing,
    applying,
    message,
  ];
}

/// The CV preview with its latest AI analysis (result screen): re-run the
/// analysis, and save the picked suggestions to the profile.
class CvResultCubit extends Cubit<CvResultState> {
  CvResultCubit(this._repository) : super(const CvResultState());

  final CvRepository _repository;

  Future<void> load() async {
    emit(const CvResultState());
    try {
      final data = await _repository.load();
      final analysis = await _repository.latestAnalysis();
      if (isClosed) return;
      emit(CvResultState(loading: false, data: data, analysis: analysis));
    } catch (e) {
      if (isClosed) return;
      emit(CvResultState(loading: false, error: ApiException.from(e).message));
    }
  }

  Future<void> analyze() async {
    if (state.analyzing || state.data == null) return;
    emit(state.copyWith(analyzing: true));
    try {
      final analysis = await _repository.analyze();
      final data = await _repository.load();
      if (isClosed) return;
      emit(state.copyWith(analyzing: false, analysis: analysis, data: data));
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(analyzing: false, message: ApiException.from(e).message),
      );
    }
  }

  Future<void> apply(List<String> keys) async {
    if (state.applying || keys.isEmpty) return;
    emit(state.copyWith(applying: true));
    try {
      final analysis = await _repository.applySuggestions(keys);
      final data = await _repository.load();
      if (isClosed) return;
      emit(
        state.copyWith(
          applying: false,
          analysis: analysis,
          data: data,
          message: tr('Профайлд хадгаллаа.'),
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(applying: false, message: ApiException.from(e).message),
      );
    }
  }
}

/// The CV data, its AI score when there is one, and how many jobs are
/// recommended for it ("CV ready").
class CvReadyCubit
    extends SubmitCubit<({CvData data, int jobs, int? aiScore})> {
  CvReadyCubit(this._repository, this._jobs);

  final CvRepository _repository;
  final JobsRepository _jobs;

  Future<void> load() => run(() async {
    final (data, page, analysis) = await (
      _repository.load(),
      _jobs.recommended(),
      // Optional: the screen falls back to the profile score.
      _repository.latestAnalysis().catchError((Object _) => null),
    ).wait;
    return (
      data: data,
      jobs: page.count,
      aiScore: analysis?.isAi == true ? analysis!.score : null,
    );
  });
}
