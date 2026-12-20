import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:joblink/app/app.dart';
import 'package:joblink/app/router.dart';
import 'package:joblink/core/di/injection.dart';
import 'package:joblink/features/auth/data/auth_repository.dart';
import 'package:joblink/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:joblink/features/cv/domain/cv_data.dart';
import 'package:joblink/features/home/data/home_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockHomeRepository extends Mock implements HomeRepository {}

const homeSummary = HomeSummary(
  cv: CvData(firstName: 'Ану'),
  matchingJobs: 24,
  newInvitations: 2,
  applications: 3,
  unread: 1,
  practiceDone: 4,
);

/// Fresh DI with an in-memory keychain and a mocked [AuthRepository].
Future<MockAuthRepository> setUpApp({bool onboarded = true}) async {
  // The tests read the Mongolian text (the test device's language is English).
  SharedPreferences.setMockInitialValues({
    'language': 'mn',
    if (onboarded) 'onboarding_completed': true,
  });
  FlutterSecureStorage.setMockInitialValues({});
  await getIt.reset();
  await configureDependencies();
  final repo = MockAuthRepository();
  when(() => repo.hasSession).thenReturn(false);
  final home = MockHomeRepository();
  when(home.load).thenAnswer((_) async => homeSummary);
  getIt
    ..unregister<AuthRepository>()
    ..registerSingleton<AuthRepository>(repo)
    ..unregister<HomeRepository>()
    ..registerSingleton<HomeRepository>(home);
  return repo;
}

Future<void> pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MondayApp(
      router: createRouter(onboarding: getIt(), auth: getIt<AuthCubit>()),
    ),
  );
  await tester.pumpAndSettle();
}
