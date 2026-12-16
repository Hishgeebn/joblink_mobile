import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/onboarding/data/onboarding_repository.dart';
import '../network/api_client.dart';
import '../network/token_storage.dart';

final getIt = GetIt.instance;

/// [tokens] can be swapped out in tests.
Future<void> configureDependencies({TokenStorage? tokens}) async {
  final prefs = await SharedPreferences.getInstance();
  final tokenStorage = tokens ?? TokenStorage();
  await tokenStorage.load();

  getIt
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerSingleton<TokenStorage>(tokenStorage)
    ..registerLazySingleton(
      () => ApiClient(
        getIt(),
        onSessionExpired: () => getIt<AuthCubit>().sessionExpired(),
      ),
    )
    ..registerLazySingleton(() => OnboardingRepository(getIt()))
    ..registerLazySingleton(() => AuthRepository(getIt(), getIt()))
    ..registerLazySingleton(() => AuthCubit(getIt()));
}
