import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/onboarding_repository.dart';

/// State is the current page index.
class OnboardingCubit extends Cubit<int> {
  OnboardingCubit(this._repository, {required this.pageCount}) : super(0);

  final OnboardingRepository _repository;
  final int pageCount;

  bool get isLastPage => state == pageCount - 1;

  void pageChanged(int index) => emit(index);

  Future<void> complete() => _repository.complete();
}
