import '../../../../core/bloc/submit_cubit.dart';

/// Runs one profile action; the data is whatever it returns.
class ProfileActionCubit<T> extends SubmitCubit<T> {
  Future<void> submit(Future<T> Function() action) => run(action);
}
