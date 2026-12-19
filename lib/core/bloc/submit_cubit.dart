import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../network/api_exception.dart';

enum SubmitStatus { idle, loading, success, failure }

/// State of a one-shot action such as a form submission.
class SubmitState<T> extends Equatable {
  const SubmitState({this.status = SubmitStatus.idle, this.data, this.error});

  final SubmitStatus status;
  final T? data;
  final String? error;

  bool get isLoading => status == SubmitStatus.loading;

  @override
  List<Object?> get props => [status, data, error];
}

/// Base for cubits that run one request and report loading, result or error.
abstract class SubmitCubit<T> extends Cubit<SubmitState<T>> {
  SubmitCubit() : super(SubmitState<T>());

  Future<void> run(Future<T> Function() action) async {
    if (state.isLoading) return;
    emit(SubmitState<T>(status: SubmitStatus.loading));
    // The screen may close while the request runs; emitting then throws.
    try {
      final data = await action();
      if (isClosed) return;
      emit(SubmitState<T>(status: SubmitStatus.success, data: data));
    } catch (e) {
      if (isClosed) return;
      emit(
        SubmitState<T>(
          status: SubmitStatus.failure,
          error: ApiException.from(e).message,
        ),
      );
    }
  }
}
