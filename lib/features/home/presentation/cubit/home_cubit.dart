import '../../../../core/bloc/submit_cubit.dart';
import '../../data/home_repository.dart';

class HomeCubit extends SubmitCubit<HomeSummary> {
  HomeCubit(this._repository);

  final HomeRepository _repository;

  Future<void> load() => run(_repository.load);
}
