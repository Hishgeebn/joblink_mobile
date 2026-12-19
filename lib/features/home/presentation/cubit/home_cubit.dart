import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/home_repository.dart';

/// The home numbers. A reload (pull-to-refresh, or coming back from a page
/// that may have changed them) keeps the last numbers on screen, so they
/// count from where they were instead of flashing to "–".
class HomeCubit extends Cubit<SubmitState<HomeSummary>> {
  HomeCubit(this._repository) : super(const SubmitState());

  final HomeRepository _repository;

  Future<void> load() async {
    if (state.isLoading) return;
    final previous = state.data;
    emit(SubmitState(status: SubmitStatus.loading, data: previous));
    try {
      final data = await _repository.load();
      if (isClosed) return;
      emit(SubmitState(status: SubmitStatus.success, data: data));
    } catch (e) {
      if (isClosed) return;
      emit(
        SubmitState(
          status: SubmitStatus.failure,
          data: previous,
          error: ApiException.from(e).message,
        ),
      );
    }
  }
}
