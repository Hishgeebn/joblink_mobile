import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:joblink/features/auth/domain/auth_user.dart';

import '../../helpers.dart';

const _user = AuthUser(
  id: 1,
  email: 'anu@example.com',
  role: 'seeker',
  firstName: 'Ану',
);
const _reset = ResetToken(uid: 'MQ', token: 'abc');

Finder _field(String label) => find.descendant(
  of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first,
  matching: find.byType(TextFormField),
);

DioException _apiError(int status, Object data) => DioException(
  requestOptions: RequestOptions(),
  response: Response(
    requestOptions: RequestOptions(),
    statusCode: status,
    data: data,
  ),
);

void main() {
  testWidgets('sign in validates, shows API errors, then opens home', (
    tester,
  ) async {
    final repo = await setUpApp();
    await pumpApp(tester);

    await tester.tap(find.text('Нэвтрэх').last);
    await tester.pumpAndSettle();
    expect(find.text('И-мэйл хаягаа оруулна уу.'), findsOneWidget);
    expect(find.text('Нууц үгээ оруулна уу.'), findsOneWidget);

    await tester.enterText(_field('E-Mail'), 'anu@example.com');
    await tester.enterText(_field('Password'), 'wrong');
    when(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(
      _apiError(401, {
        'detail': 'No active account found with the given credentials',
      }),
    );
    await tester.tap(find.text('Нэвтрэх').last);
    await tester.pumpAndSettle();
    expect(find.text('Имэйл эсвэл нууц үг буруу байна.'), findsOneWidget);

    when(() => repo.login(email: 'anu@example.com', password: 'Secret123'))
        .thenAnswer((_) async => _user);
    await tester.enterText(_field('Password'), 'Secret123');
    await tester.tap(find.text('Нэвтрэх').last);
    await tester.pumpAndSettle();
    expect(find.text('Сайн байна уу?'), findsOneWidget);
  });

  testWidgets('Google button signs in; closing the prompt stays put', (
    tester,
  ) async {
    final repo = await setUpApp();
    await pumpApp(tester);

    when(repo.loginWithGoogle).thenAnswer((_) async => null);
    await tester.tap(find.text('Google хаягаар үргэлжлүүлэх'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot Your Password?'), findsOneWidget);

    when(repo.loginWithGoogle).thenAnswer((_) async => _user);
    await tester.tap(find.text('Google хаягаар үргэлжлүүлэх'));
    await tester.pumpAndSettle();
    expect(find.text('Сайн байна уу?'), findsOneWidget);
  });

  testWidgets('sign up registers a seeker and opens home', (tester) async {
    final repo = await setUpApp();
    await pumpApp(tester);
    await tester.tap(find.text('Бүртгүүлэх'));
    await tester.pumpAndSettle();

    when(
      () => repo.register(
        email: 'anu@example.com',
        password: 'Secret123',
        firstName: 'Ану',
        lastName: 'Бат',
      ),
    ).thenAnswer((_) async => _user);
    await tester.enterText(_field('E-Mail'), 'anu@example.com');
    await tester.enterText(_field('Нэр'), 'Ану');
    await tester.enterText(_field('Овог'), 'Бат');
    await tester.enterText(_field('Password'), 'short');
    await tester.tap(find.text('Бүртгүүлэх').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Нууц үг хэт богино байна (хамгийн багадаа 8 тэмдэгт).'),
      findsOneWidget,
    );
    verifyNever(
      () => repo.register(
        email: any(named: 'email'),
        password: any(named: 'password'),
        firstName: any(named: 'firstName'),
        lastName: any(named: 'lastName'),
      ),
    );

    await tester.enterText(_field('Password'), 'Secret123');
    await tester.tap(find.text('Бүртгүүлэх').last);
    await tester.pumpAndSettle();
    expect(find.text('Сайн байна уу?'), findsOneWidget);
  });

  testWidgets('forgot password: code, new password, success, back to sign in', (
    tester,
  ) async {
    final repo = await setUpApp();
    when(() => repo.requestPasswordReset('anu@example.com'))
        .thenAnswer((_) async {});
    when(() => repo.verifyResetCode(email: 'anu@example.com', code: '123456'))
        .thenAnswer((_) async => _reset);
    when(() => repo.confirmPasswordReset(_reset, 'NewSecret1'))
        .thenAnswer((_) async {});
    await pumpApp(tester);

    await tester.tap(find.text('Forgot Your Password?'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('Нууц үгээ мартсан уу?'), 'anu@example.com');
    await tester.tap(find.text('Код Илгээх'));
    await tester.pumpAndSettle();

    expect(
      find.text('anu@example.com хаягт илгээсэн 6 оронтой кодыг оруулна уу.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();

    expect(find.text('Нууц үгээ шинэчлэх'), findsOneWidget);
    await tester.enterText(_field('Шинэ нууц үг'), 'newsecret1');
    await tester.enterText(_field('Шинэ нууц үг давтах'), 'newsecret1');
    await tester.tap(find.text('Нууц Үг Шинэчлэх'));
    await tester.pumpAndSettle();
    expect(find.text('Нууц үг доорх шаардлагыг хангах ёстой.'), findsOneWidget);

    await tester.enterText(_field('Шинэ нууц үг'), 'NewSecret1');
    await tester.enterText(_field('Шинэ нууц үг давтах'), 'NewSecret1');
    await tester.tap(find.text('Нууц Үг Шинэчлэх'));
    await tester.pumpAndSettle();
    expect(find.text('Нууц үг амжилттай шинэчлэгдлээ!'), findsOneWidget);

    await tester.tap(find.text('Дуусгах'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot Your Password?'), findsOneWidget);
    verify(() => repo.confirmPasswordReset(_reset, 'NewSecret1')).called(1);
  });
}
