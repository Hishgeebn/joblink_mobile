import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:joblink/app/routes.dart';
import 'package:joblink/core/di/injection.dart';
import 'package:joblink/core/theme/app_colors.dart';
import 'package:joblink/core/theme/theme_cubit.dart';
import 'package:joblink/features/auth/domain/auth_user.dart';
import 'package:joblink/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:joblink/features/profile/data/profile_repository.dart';

import '../helpers.dart';

class MockProfileRepository extends Mock implements ProfileRepository {}

const _user = AuthUser(
  id: 1,
  email: 'anu@example.com',
  role: 'seeker',
  firstName: 'Анужин',
  lastName: 'Бат',
);

Future<MockProfileRepository> _signedIn(WidgetTester tester) async {
  final auth = await setUpApp();
  when(() => auth.hasSession).thenReturn(true);
  when(auth.me).thenAnswer((_) async => _user);
  final repo = MockProfileRepository();
  getIt
    ..unregister<ProfileRepository>()
    ..registerSingleton<ProfileRepository>(repo);
  await pumpApp(tester);
  tester.view.physicalSize =
      const Size(390, 1600) * 3; // room for the long forms
  getIt<AuthCubit>().signedIn(_user);
  await tester.pumpAndSettle();
  return repo;
}

void _go(WidgetTester tester, String route) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push(route);

void main() {
  tearDown(() => AppColors.use(dark: false, accent: AppAccent.purple));

  test(
    'dark theme and accent swap the colour tokens and are remembered',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = ThemeCubit(prefs);
      final light = AppColors.bgPrimary;
      await cubit.apply(
        const ThemeSettings(dark: true, accent: AppAccent.teal),
      );
      expect(AppColors.isDark, isTrue);
      expect(AppColors.bgPrimary, isNot(light));
      expect(AppColors.btnPrimary, isNot(AppPalette.light.btnPrimary));
      expect(
        ThemeCubit(prefs).state,
        const ThemeSettings(dark: true, accent: AppAccent.teal),
      );
    },
  );

  testWidgets('deleting the account needs the password, then signs out', (
    tester,
  ) async {
    final repo = await _signedIn(tester);
    when(
      () => repo.deleteAccount(
        password: 'wrong',
        confirm: '',
        reason: 'not_using',
      ),
    ).thenThrow(
      DioException(
        requestOptions: RequestOptions(),
        response: Response(
          requestOptions: RequestOptions(),
          statusCode: 400,
          data: {
            'password': ['Password is incorrect.'],
          },
        ),
      ),
    );
    when(
      () => repo.deleteAccount(
        password: 'Secret123',
        confirm: '',
        reason: 'not_using',
      ),
    ).thenAnswer((_) async {});

    _go(tester, Routes.deleteAccount);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Апп ашиглахаа больсон'));
    await tester.ensureVisible(find.text('Бүртгэл устгах').last);
    await tester.tap(find.text('Бүртгэл устгах').last);
    await tester.pumpAndSettle();
    expect(find.text('Та итгэлтэй байна уу?'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'wrong');
    await tester.tap(find.text('Бүртгэл устгах').last);
    await tester.pumpAndSettle();
    expect(find.text('Нууц үг буруу байна.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Secret123');
    await tester.tap(find.text('Бүртгэл устгах').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Forgot Your Password?'),
      findsOneWidget,
    ); // back on sign in
  });

  testWidgets('changing email: password, then the code from the new address', (
    tester,
  ) async {
    final repo = await _signedIn(tester);
    when(
      () => repo.requestEmailChange(
        newEmail: 'new@example.com',
        password: 'Secret123',
      ),
    ).thenAnswer((_) async {});
    when(() => repo.confirmEmailChange('123456'))
        .thenAnswer((_) async => _user.copyWith(email: 'new@example.com'));

    _go(tester, Routes.email);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'new@example.com');
    await tester.enterText(find.byType(TextFormField).last, 'Secret123');
    await tester.tap(find.text('Баталгаажуулах'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'new@example.com хаяг руу илгээсэн 6 оронтой кодыг оруулна уу.',
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();
    expect(find.text('И-мэйл амжилттай баталгаажлаа'), findsOneWidget);
    await tester.tap(find.text('Дуусгах'));
    await tester.pumpAndSettle();
    expect(getIt<AuthCubit>().state.user?.email, 'new@example.com');
  });
}
