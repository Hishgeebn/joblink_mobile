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

import '../helpers.dart';

class MockJobs extends Mock implements JobsRepository {}

void main() {
  test('new and closing-soon follow the dates', () {
    const co = Company(id: 1, name: 'Acme');
    final now = DateTime.now();
    expect(
      Job(
        id: 1,
        title: 'a',
        company: co,
        publishedAt: now.subtract(const Duration(days: 2)),
      ).isNew,
      isTrue,
    );
    expect(
      Job(
        id: 1,
        title: 'a',
        company: co,
        publishedAt: now.subtract(const Duration(days: 30)),
      ).isNew,
      isFalse,
    );
    expect(
      Job(
        id: 1,
        title: 'a',
        company: co,
        deadline: now.add(const Duration(days: 3)),
      ).closingSoon,
      isTrue,
    );
    expect(
      Job(
        id: 1,
        title: 'a',
        company: co,
        deadline: now.add(const Duration(days: 30)),
      ).closingSoon,
      isFalse,
    );
  });

  testWidgets('saved tab lists, searches and unsaves', (tester) async {
    final auth = await setUpApp();
    when(() => auth.hasSession).thenReturn(true);
    when(auth.me).thenAnswer(
      (_) async => const AuthUser(id: 1, email: 'a@b.mn', role: 'seeker'),
    );
    final jobs = MockJobs();
    getIt
      ..unregister<JobsRepository>()
      ..registerSingleton<JobsRepository>(jobs);
    const co = Company(id: 1, name: 'Мобиком');
    final now = DateTime.now();
    when(() => jobs.saved(page: 1)).thenAnswer(
      (_) async => (
        items: [
          Job(
            id: 1,
            title: 'Frontend хөгжүүлэгч',
            company: co,
            isSaved: true,
            publishedAt: now,
          ),
          Job(
            id: 2,
            title: 'Нягтлан',
            company: co,
            isSaved: true,
            deadline: now.add(const Duration(days: 2)),
          ),
        ],
        count: 2,
        hasMore: false,
      ),
    );
    when(() => jobs.setSaved(1, false)).thenAnswer((_) async {});
    await pumpApp(tester);
    tester.view.physicalSize = const Size(390, 1400) * 3;
    getIt<AuthCubit>().signedIn(
      const AuthUser(id: 1, email: 'a@b.mn', role: 'seeker'),
    );
    await tester.pumpAndSettle();

    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(Routes.saved);
    await tester.pumpAndSettle();
    expect(find.text('Бүгд 2'), findsOneWidget);
    expect(find.text('Шинэ 1'), findsOneWidget);
    expect(find.text('Хугацаа дуусах гэж буй 1'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'нягт');
    await tester.pumpAndSettle();
    expect(find.text('Frontend хөгжүүлэгч'), findsNothing);
    expect(find.text('Нягтлан'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Хадгалсанаас хасах').first);
    await tester.pumpAndSettle();
    verify(() => jobs.setSaved(1, false)).called(1);
    expect(find.text('Frontend хөгжүүлэгч'), findsNothing);
    expect(find.text('Бүгд 1'), findsOneWidget);
  });

  testWidgets('a failed unsave puts the job back and says why', (tester) async {
    final jobs = await _signIn(tester);
    when(() => jobs.setSaved(1, false)).thenThrow(Exception('offline'));
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(Routes.saved);
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Хадгалсанаас хасах').first);
    await tester.pumpAndSettle();
    verify(() => jobs.setSaved(1, false)).called(1);
    expect(find.text('Frontend хөгжүүлэгч'), findsOneWidget);
    expect(find.text('Бүгд 2'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('coming back to the tab picks up jobs saved elsewhere', (
    tester,
  ) async {
    final jobs = await _signIn(tester);
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    router.go(Routes.saved);
    await tester.pumpAndSettle();
    expect(find.text('Бүгд 2'), findsOneWidget);

    router.go(Routes.home);
    await tester.pumpAndSettle();
    when(() => jobs.saved(page: 1)).thenAnswer(
      (_) async =>
          (items: [..._jobs, _job(3, 'Дизайнер')], count: 3, hasMore: false),
    );
    router.go(Routes.saved);
    await tester.pumpAndSettle();
    expect(find.text('Бүгд 3'), findsOneWidget);
    expect(find.text('Дизайнер'), findsOneWidget);
  });
}

const _co = Company(id: 1, name: 'Мобиком');

Job _job(int id, String title, {DateTime? publishedAt, DateTime? deadline}) =>
    Job(
      id: id,
      title: title,
      company: _co,
      isSaved: true,
      publishedAt: publishedAt,
      deadline: deadline,
    );

final _jobs = [
  _job(1, 'Frontend хөгжүүлэгч', publishedAt: DateTime.now()),
  _job(2, 'Нягтлан', deadline: DateTime.now().add(const Duration(days: 2))),
];

/// A signed-in seeker with [_jobs] saved.
Future<MockJobs> _signIn(WidgetTester tester) async {
  final auth = await setUpApp();
  when(() => auth.hasSession).thenReturn(true);
  when(auth.me).thenAnswer(
    (_) async => const AuthUser(id: 1, email: 'a@b.mn', role: 'seeker'),
  );
  final jobs = MockJobs();
  getIt
    ..unregister<JobsRepository>()
    ..registerSingleton<JobsRepository>(jobs);
  when(() => jobs.saved(page: 1))
      .thenAnswer((_) async => (items: _jobs, count: 2, hasMore: false));
  await pumpApp(tester);
  tester.view.physicalSize = const Size(390, 1400) * 3;
  getIt<AuthCubit>().signedIn(
    const AuthUser(id: 1, email: 'a@b.mn', role: 'seeker'),
  );
  await tester.pumpAndSettle();
  return jobs;
}
