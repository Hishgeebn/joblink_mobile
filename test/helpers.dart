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

class MockAuthRepository extends Mock implements AuthRepository {}

/// Fresh DI with an in-memory keychain and a mocked [AuthRepository].
Future<MockAuthRepository> setUpApp({bool onboarded = true}) async {
  SharedPreferences.setMockInitialValues({
    if (onboarded) 'onboarding_completed': true,
  });
  FlutterSecureStorage.setMockInitialValues({});
  await getIt.reset();
  await configureDependencies();
  final repo = MockAuthRepository();
  when(() => repo.hasSession).thenReturn(false);
  getIt
    ..unregister<AuthRepository>()
    ..registerSingleton<AuthRepository>(repo);
  return repo;
}

Future<void> pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    JobLinkApp(
      router: createRouter(onboarding: getIt(), auth: getIt<AuthCubit>()),
    ),
  );
  await tester.pumpAndSettle();
}
