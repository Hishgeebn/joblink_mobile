import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/jobs_repository.dart';
import '../../domain/job.dart';

class JobDetailState extends Equatable {
  const JobDetailState({
    this.job,
    this.company,
    this.applied = false,
    this.error,
  });

  final Job? job;
  final CompanyProfile? company;
  final bool applied;
  final String? error;

  @override
  List<Object?> get props => [job, company, applied, error];
}

class JobDetailCubit extends Cubit<JobDetailState> {
  JobDetailCubit(this._repository, this.jobId) : super(const JobDetailState());

  final JobsRepository _repository;
  final int jobId;

  Future<void> load() async {
    if (state.error != null) {
      // Retrying: show the spinner again rather than the old failure.
      emit(
        JobDetailState(
          job: state.job,
          company: state.company,
          applied: state.applied,
        ),
      );
    }
    try {
      final (job, applied) = await (
        _repository.job(jobId),
        _repository.appliedJobIds(),
      ).wait;
      if (isClosed) return;
      emit(
        JobDetailState(
          job: job,
          company: state.company,
          applied: applied.contains(jobId),
        ),
      );
      if (job.company.slug.isNotEmpty && state.company == null) {
        final company = await _repository.company(job.company.slug);
        if (isClosed) return;
        emit(
          JobDetailState(
            job: state.job,
            company: company,
            applied: state.applied,
          ),
        );
      }
    } catch (e) {
      if (isClosed) return;
      emit(
        JobDetailState(
          job: state.job,
          company: state.company,
          applied: state.applied,
          error: ApiException.from(_cause(e)).message,
        ),
      );
    }
  }

  /// A bookmark request is out; taps wait for it so the two can't race.
  bool _saving = false;

  Future<void> toggleSaved() async {
    final job = state.job;
    if (job == null || _saving) return;
    _saving = true;
    final saved = !job.isSaved;
    emit(
      JobDetailState(
        job: job.withSaved(saved),
        company: state.company,
        applied: state.applied,
      ),
    );
    try {
      await _repository.setSaved(job.id, saved);
    } catch (_) {
      if (!isClosed) {
        emit(
          JobDetailState(
            job: job,
            company: state.company,
            applied: state.applied,
          ),
        );
      }
    } finally {
      _saving = false;
    }
  }

  void markApplied() => emit(
    JobDetailState(job: state.job, company: state.company, applied: true),
  );
}

/// The request failure behind [e]: `.wait` on a record wraps it, which would
/// otherwise read as an unknown error instead of "no network" or a 404.
Object _cause(Object e) {
  if (e case ParallelWaitError(errors: (AsyncError? a, AsyncError? b))) {
    return (a ?? b)?.error ?? e;
  }
  return e;
}
