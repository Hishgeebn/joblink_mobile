import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:joblink/app/routes.dart';
import 'package:joblink/core/di/injection.dart';
import 'package:joblink/core/l10n/app_language.dart';
import 'package:joblink/core/theme/app_colors.dart';
import 'package:joblink/core/theme/theme_cubit.dart';
import 'package:joblink/features/auth/domain/auth_user.dart';
import 'package:joblink/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:joblink/features/profile/data/profile_repository.dart';
import 'package:joblink/shared/widgets/app_button.dart';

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
    expect(find.text('Баталгаажуулах код'), findsNothing); // left the screen
  });

  AppButton saveButton(WidgetTester tester, String label) => tester.widget(
    find.ancestor(of: find.text(label), matching: find.byType(AppButton)),
  );

  testWidgets('personal info saves only once something changed', (
    tester,
  ) async {
    final repo = await _signedIn(tester);
    when(repo.personal)
        .thenAnswer((_) async => (location: 'Улаанбаатар', gender: ''));
    when(
      () => repo.savePersonal(
        firstName: 'Ану',
        lastName: 'Бат',
        location: 'Улаанбаатар',
      ),
    ).thenAnswer((_) async => _user.copyWith(firstName: 'Ану'));

    _go(tester, Routes.personalInfo);
    await tester.pumpAndSettle();
    expect(find.text('Улаанбаатар'), findsOneWidget); // loaded
    expect(saveButton(tester, 'Мэдээлэл Хадгалах').onPressed, isNull);

    await tester.enterText(find.widgetWithText(TextFormField, 'Анужин'), 'Ану');
    await tester.pump();
    expect(saveButton(tester, 'Мэдээлэл Хадгалах').onPressed, isNotNull);
    await tester.tap(find.text('Мэдээлэл Хадгалах'));
    await tester.pumpAndSettle();
    expect(getIt<AuthCubit>().state.user?.firstName, 'Ану');
  });

  testWidgets('personal info: optional gender is loaded, changed and saved', (
    tester,
  ) async {
    final repo = await _signedIn(tester);
    when(repo.personal)
        .thenAnswer((_) async => (location: 'Улаанбаатар', gender: 'female'));
    when(
      () => repo.savePersonal(
        firstName: any(named: 'firstName'),
        lastName: any(named: 'lastName'),
        location: any(named: 'location'),
        gender: any(named: 'gender'),
      ),
    ).thenAnswer((_) async => _user);

    _go(tester, Routes.personalInfo);
    await tester.pumpAndSettle();
    expect(find.text('Эмэгтэй'), findsOneWidget);
    expect(find.text('Заавал биш'), findsOneWidget);
    expect(saveButton(tester, 'Мэдээлэл Хадгалах').onPressed, isNull);

    await tester.tap(find.text('Эмэгтэй'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Хариулахгүй').last);
    await tester.pumpAndSettle();
    expect(find.text('Сонгох'), findsOneWidget);
    await tester.ensureVisible(find.text('Мэдээлэл Хадгалах'));
    await tester.tap(find.text('Мэдээлэл Хадгалах'));
    await tester.pumpAndSettle();
    verify(
      () => repo.savePersonal(
        firstName: any(named: 'firstName'),
        lastName: any(named: 'lastName'),
        location: 'Улаанбаатар',
        gender: '',
      ),
    ).called(1);
  });

  testWidgets('phone: checked, saved only when changed, then celebrated', (
    tester,
  ) async {
    final repo = await _signedIn(tester);
    when(() => repo.savePhone('99112233'))
        .thenAnswer((_) async => _user.copyWith(phone: '99112233'));

    _go(tester, Routes.phone);
    await tester.pumpAndSettle();
    expect(saveButton(tester, 'Хадгалах').onPressed, isNull);

    await tester.enterText(find.byType(TextFormField), 'abc');
    await tester.pump();
    await tester.tap(find.text('Хадгалах'));
    await tester.pumpAndSettle();
    expect(find.text('Утасны дугаар буруу байна.'), findsOneWidget);
    verifyNever(() => repo.savePhone(any()));

    await tester.enterText(find.byType(TextFormField), '99112233');
    await tester.tap(find.text('Хадгалах'));
    await tester.pumpAndSettle();
    expect(find.text('Утасны дугаар хадгалагдлаа'), findsOneWidget);
    await tester.tap(find.text('Дуусгах'));
    await tester.pumpAndSettle();
    expect(getIt<AuthCubit>().state.user?.phone, '99112233');
  });

  testWidgets(
    'email code: resend after the wait, and back returns to the form',
    (tester) async {
      final repo = await _signedIn(tester);
      when(
        () => repo.requestEmailChange(
          newEmail: 'new@example.com',
          password: 'Secret123',
        ),
      ).thenAnswer((_) async {});

      _go(tester, Routes.email);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'new@example.com',
      );
      await tester.enterText(find.byType(TextFormField).last, 'Secret123');
      await tester.tap(find.text('Баталгаажуулах'));
      await tester.pumpAndSettle();
      expect(find.text('Код илгээх (01:00)'), findsOneWidget);

      await tester.pump(const Duration(seconds: 61));
      await tester.tap(find.text('Код илгээх'));
      await tester.pumpAndSettle();
      verify(
        () => repo.requestEmailChange(
          newEmail: 'new@example.com',
          password: 'Secret123',
        ),
      ).called(2);
      expect(find.text('Код дахин илгээлээ.'), findsOneWidget);

      await tester.tap(find.byTooltip('Буцах'));
      await tester.pumpAndSettle();
      expect(
        find.text('Таны и-мэйлийг баталгаажуулах код илгээнэ.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('appearance: save waits for a change, then applies it', (
    tester,
  ) async {
    await _signedIn(tester);
    _go(tester, Routes.appearance);
    await tester.pumpAndSettle();
    expect(saveButton(tester, 'Хадгалах').onPressed, isNull);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Хадгалах'));
    await tester.pumpAndSettle();
    expect(getIt<ThemeCubit>().state.dark, isTrue);
  });

  testWidgets('a new language shows at once, on the screen below too', (
    tester,
  ) async {
    addTearDown(() => AppLanguage.current = AppLanguage.mn);
    await _signedIn(tester);
    _go(tester, Routes.settings);
    await tester.pumpAndSettle();
    _go(tester, Routes.language);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Англи хэл'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Хадгалах'));
    await tester.pumpAndSettle();

    expect(getIt<LanguageCubit>().state, AppLanguage.en);
    // Back on the settings page, already in English, without leaving it.
    expect(find.text('Language Settings'), findsOneWidget);
    expect(find.text('Хэлний Тохиргоо'), findsNothing);
    // And the tabs under it.
    expect(find.text('Home', skipOffstage: false), findsOneWidget);
    expect(find.text('Нүүр', skipOffstage: false), findsNothing);
  });
}
