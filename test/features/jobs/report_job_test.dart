import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:joblink/app/routes.dart';
import 'package:joblink/core/di/injection.dart';
import 'package:joblink/features/auth/domain/auth_user.dart';
import 'package:joblink/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:joblink/features/jobs/data/jobs_repository.dart';
import 'package:joblink/features/jobs/domain/job.dart';

import '../../helpers.dart';

class MockJobs extends Mock implements JobsRepository {}

const _seeker = AuthUser(id: 1, email: 'a@b.mn', role: 'seeker');

/// A signed-in seeker on the detail page of job 5.
Future<MockJobs> _openJob(WidgetTester tester) async {
  final auth = await setUpApp();
  when(() => auth.hasSession).thenReturn(true);
  when(auth.me).thenAnswer((_) async => _seeker);
  final jobs = MockJobs();
  getIt
    ..unregister<JobsRepository>()
    ..registerSingleton<JobsRepository>(jobs);
  when(() => jobs.job(5)).thenAnswer(
    (_) async => const Job(
      id: 5,
      title: 'Frontend хөгжүүлэгч',
      company: Company(id: 1, name: 'Мобиком'),
    ),
  );
  when(jobs.appliedJobIds).thenAnswer((_) async => <int>{});
  await pumpApp(tester);
  getIt<AuthCubit>().signedIn(_seeker);
  await tester.pumpAndSettle();
  GoRouter.of(tester.element(find.byType(Scaffold).first)).push(Routes.job(5));
  await tester.pumpAndSettle();
  return jobs;
}

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Бусад үйлдэл'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Мэдэгдэх'));
  await tester.pumpAndSettle();
  expect(find.text('Зарын талаар мэдэгдэх'), findsOneWidget);
}

Finder get _send => find.text('Илгээх');

void main() {
  testWidgets('a seeker picks a reason, comments and sends the report', (
    tester,
  ) async {
    final jobs = await _openJob(tester);
    when(
      () => jobs.report(
        5,
        reason: any(named: 'reason'),
        comment: any(named: 'comment'),
      ),
    ).thenAnswer((_) async {});
    await _openSheet(tester);
    for (final label in reportReasonLabels.values) {
      expect(find.text(label), findsOneWidget);
    }

    // Nothing is sent before a reason is picked.
    await tester.tap(_send);
    await tester.pumpAndSettle();
    verifyNever(
      () => jobs.report(
        any(),
        reason: any(named: 'reason'),
        comment: any(named: 'comment'),
      ),
    );

    await tester.tap(find.text('Цалингийн мэдээлэл буруу'));
    await tester.enterText(find.byType(TextField), 'Цалин өөр байсан');
    await tester.pumpAndSettle();
    await tester.ensureVisible(_send);
    await tester.tap(_send);
    await tester.pumpAndSettle();

    verify(
      () => jobs.report(5, reason: 'wrong_salary', comment: 'Цалин өөр байсан'),
    ).called(1);
    expect(find.text('Зарын талаар мэдэгдэх'), findsNothing);
    expect(find.text('Мэдэгдэл илгээгдлээ. Баярлалаа!'), findsOneWidget);
  });

  testWidgets('the server\'s reason for refusing shows in the sheet', (
    tester,
  ) async {
    final jobs = await _openJob(tester);
    const detail = 'Та энэ зарын талаар мэдээлсэн байна. Админ шалгаж байна.';
    when(
      () => jobs.report(
        5,
        reason: any(named: 'reason'),
        comment: any(named: 'comment'),
      ),
    ).thenThrow(
      DioException(
        requestOptions: RequestOptions(),
        response: Response(
          requestOptions: RequestOptions(),
          statusCode: 400,
          data: {'detail': detail},
        ),
      ),
    );
    await _openSheet(tester);
    await tester.tap(find.text('Залилан, луйвар'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(_send);
    await tester.tap(_send);
    await tester.pumpAndSettle();

    expect(find.text(detail), findsOneWidget);
    expect(find.text('Зарын талаар мэдэгдэх'), findsOneWidget);
  });

  testWidgets('an HR account gets no report menu', (tester) async {
    await _openJob(tester);
    getIt<AuthCubit>().signedIn(
      const AuthUser(id: 2, email: 'hr@b.mn', role: 'hr'),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Бусад үйлдэл'), findsNothing);
  });
}
