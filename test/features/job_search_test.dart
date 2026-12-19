import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:joblink/app/routes.dart';
import 'package:joblink/core/di/injection.dart';
import 'package:joblink/features/auth/domain/auth_user.dart';
import 'package:joblink/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:joblink/features/cv/data/cv_repository.dart';
import 'package:joblink/features/cv/domain/cv_data.dart';
import 'package:joblink/features/jobs/data/jobs_repository.dart';
import 'package:joblink/features/jobs/domain/job.dart';
import 'package:joblink/features/jobs/domain/job_filters.dart';

import '../helpers.dart';

class MockJobs extends Mock implements JobsRepository {}

class MockCv extends Mock implements CvRepository {}

const _company = Company(id: 1, name: 'Mobicom LLC', slug: 'mobicom');
final _job = Job(
  id: 5,
  title: 'Бүтээгдэхүүний дизайнер',
  company: _company,
  budget: 3500000,
  duties: 'Wireframe хийх',
  featured: true,
);

void main() {
  setUpAll(() {
    registerFallbackValue(const JobFilters());
    registerFallbackValue(JobSort.match);
  });

  Future<MockJobs> setUp(WidgetTester tester) async {
    final auth = await setUpApp();
    when(() => auth.hasSession).thenReturn(true);
    when(auth.me).thenAnswer(
      (_) async => const AuthUser(id: 1, email: 'a@b.mn', role: 'seeker'),
    );
    final jobs = MockJobs();
    final cv = MockCv();
    when(cv.load).thenAnswer(
      (_) async => const CvData(firstName: 'Ану', headline: 'Дизайнер'),
    );
    getIt
      ..unregister<JobsRepository>()
      ..registerSingleton<JobsRepository>(jobs)
      ..unregister<CvRepository>()
      ..registerSingleton<CvRepository>(cv);
    when(
      () => jobs.search(
        query: any(named: 'query'),
        filters: any(named: 'filters'),
        sort: any(named: 'sort'),
        page: any(named: 'page'),
      ),
    ).thenAnswer(
      (_) async => (items: [JobHit(_job, score: 92)], count: 1, hasMore: false),
    );
    when(() => jobs.setSaved(any(), any())).thenAnswer((_) async {});
    await pumpApp(tester);
    tester.view.physicalSize = const Size(390, 1400) * 3;
    getIt<AuthCubit>().signedIn(
      const AuthUser(id: 1, email: 'a@b.mn', role: 'seeker'),
    );
    await tester.pumpAndSettle();
    return jobs;
  }

  testWidgets('search lists jobs with their fit, and the bookmark saves', (
    tester,
  ) async {
    final jobs = await setUp(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(Routes.jobs);
    await tester.pumpAndSettle();
    expect(find.text('Бүтээгдэхүүний дизайнер'), findsOneWidget);
    expect(find.text('Танд 92% тохирно'), findsOneWidget);
    expect(find.text('Онцлох ажлын байр'), findsOneWidget);
    expect(find.text('AI-ээр эрэмбэлсэн'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'дизайнер');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    verify(
      () => jobs.search(
        query: 'дизайнер',
        filters: any(named: 'filters'),
        sort: JobSort.match,
        page: 1,
      ),
    ).called(1);

    await tester.tap(find.bySemanticsLabel('Хадгалах'));
    await tester.pumpAndSettle();
    verify(() => jobs.setSaved(5, true)).called(1);
    expect(find.bySemanticsLabel('Хадгалсанаас хасах'), findsOneWidget);
  });

  testWidgets('applying from the job page: choose CV, confirm, done', (
    tester,
  ) async {
    final jobs = await setUp(tester);
    when(() => jobs.job(5)).thenAnswer((_) async => _job);
    when(jobs.appliedJobIds).thenAnswer((_) async => <int>{});
    when(() => jobs.company('mobicom')).thenAnswer(
      (_) async => const CompanyProfile(
        name: 'Mobicom LLC',
        tagline: 'Үүрэн телефоны оператор',
      ),
    );
    when(() => jobs.apply(5)).thenAnswer((_) async {});

    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .push(Routes.job(5));
    await tester.pumpAndSettle();
    expect(find.text('Wireframe хийх'), findsOneWidget);
    expect(find.text('Үүрэн телефоны оператор'), findsOneWidget);

    await tester.tap(find.text('CV илгээх'));
    await tester.pumpAndSettle();
    expect(find.text('Ямар CV илгээх вэ?'), findsOneWidget);
    await tester.tap(find.text('Үргэлжлүүлэх'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Баталгаажуулах'));
    await tester.pumpAndSettle();
    verify(() => jobs.apply(5)).called(1);
    expect(find.text('Хүсэлт амжилттай илгээгдлээ!'), findsOneWidget);
    expect(
      find.text('Таны CV Mobicom LLC-д амжилттай хүргэгдлээ.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Дуусгах'));
    await tester.pumpAndSettle();
    expect(find.text('CV илгээсэн'), findsOneWidget);
  });
}
