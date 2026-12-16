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
    try {
      final (job, applied) = await (
        _repository.job(jobId),
        _repository.appliedJobIds(),
      ).wait;
      emit(JobDetailState(job: job, applied: applied.contains(jobId)));
      if (job.company.slug.isNotEmpty) {
        final company = await _repository.company(job.company.slug);
        emit(
          JobDetailState(
            job: state.job,
            company: company,
            applied: state.applied,
          ),
        );
      }
    } catch (e) {
      emit(
        JobDetailState(
          job: state.job,
          company: state.company,
          applied: state.applied,
          error: ApiException.from(e).message,
        ),
      );
    }
  }

  Future<void> toggleSaved() async {
    final job = state.job;
    if (job == null) return;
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
      emit(
        JobDetailState(
          job: job,
          company: state.company,
          applied: state.applied,
        ),
      );
    }
  }

  void markApplied() => emit(
    JobDetailState(job: state.job, company: state.company, applied: true),
  );
}
