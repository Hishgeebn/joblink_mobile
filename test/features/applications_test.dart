import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Page;
import 'package:mocktail/mocktail.dart';

import 'package:joblink/app/routes.dart';
import 'package:joblink/core/bloc/submit_cubit.dart';
import 'package:joblink/core/di/injection.dart';
import 'package:joblink/features/applications/data/application_repository.dart';
import 'package:joblink/features/applications/domain/application.dart';
import 'package:joblink/features/home/presentation/cubit/home_cubit.dart';
import 'package:joblink/features/jobs/data/jobs_repository.dart';
import 'package:joblink/features/jobs/domain/job.dart';
import 'package:joblink/features/jobs/domain/job_filters.dart';
import 'package:joblink/features/jobs/presentation/cubit/recommended_cubit.dart';

import '../helpers.dart';

class MockApplicationRepository extends Mock implements ApplicationRepository {}

class MockJobsRepository extends Mock implements JobsRepository {}

const _company = Company(id: 3, name: 'Мобиком', slug: 'mobicom');

final _application = Application(
  id: 5,
  jobTitle: 'UI/UX Engineer',
  company: _company,
  status: 'reviewing',
  createdAt: DateTime(2026, 12, 10),
  updatedAt: DateTime(2026, 12, 17),
  jobId: 9,
  coverLetter: 'Сайн байна уу, би энэ ажилд...',
  resumeUrl: 'https://cdn.example.com/resumes/My_CV.pdf',
);

MatchedJob _match(int id) => MatchedJob(
  job: Job(id: id, title: 'Job $id', company: _company),
  score: 90,
);

void main() {
  setUpAll(() => registerFallbackValue(const JobFilters()));

  test('the application JSON carries what the detail page shows', () {
    final a = Application.fromJson({
      'id': 5,
      'job': {
        'id': 9,
        'title': 'UI/UX Engineer',
        'company': {'id': 3, 'name': 'Мобиком', 'slug': 'mobicom'},
      },
      'profile': {'resume': 'https://cdn.example.com/My_CV.pdf'},
      'status': 'shortlisted',
      'cover_letter': 'Сайн байна уу',
      'created_at': '2026-12-10T10:00:00Z',
      'status_changed_at': '2026-12-17T10:00:00Z',
    });
    expect(a.jobId, 9);
    expect(a.company.slug, 'mobicom');
    expect(a.resumeUrl, 'https://cdn.example.com/My_CV.pdf');
    expect(a.updatedAt, DateTime.utc(2026, 12, 17, 10));
    expect(a.stageLabel, 'Шалгарсан');
  });

  test('a refresh during a page load does not list the jobs twice', () async {
    final repo = MockJobsRepository();
    final first = Completer<Page<MatchedJob>>();
    var calls = 0;
    when(
      () => repo.recommended(
        filters: any(named: 'filters'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((_) {
      calls++;
      return calls == 1
          ? first.future
          : Future.value((items: [_match(1)], count: 1, hasMore: false));
    });
    final cubit = RecommendedCubit(repo);
    final initial = cubit.loadMore();
    // Pull to refresh with the same filters while the first page is out.
    await cubit.applyFilters(cubit.state.filters);
    first.complete((items: [_match(1)], count: 1, hasMore: false));
    await initial;
    expect(cubit.state.jobs.map((m) => m.job.id), [1]);
    await cubit.close();
  });

  test('a failed home refresh keeps the last numbers', () async {
    final repo = MockHomeRepository();
    when(repo.load).thenAnswer((_) async => homeSummary);
    final cubit = HomeCubit(repo);
    await cubit.load();
    when(repo.load).thenThrow(Exception('offline'));
    await cubit.load();
    expect(cubit.state.status, SubmitStatus.failure);
    expect(cubit.state.data, homeSummary);
    await cubit.close();
  });

  testWidgets('an application opens its details', (tester) async {
    final auth = await setUpApp();
    when(() => auth.hasSession).thenReturn(true);
    final applications = MockApplicationRepository();
    final jobs = MockJobsRepository();
    getIt
      ..unregister<ApplicationRepository>()
      ..registerSingleton<ApplicationRepository>(applications)
      ..unregister<JobsRepository>()
      ..registerSingleton<JobsRepository>(jobs);
    when(applications.mine)
        .thenAnswer((_) async => (items: [_application], count: 1));
    when(() => applications.get(5)).thenAnswer((_) async => _application);
    when(() => jobs.job(9)).thenAnswer(
      (_) async => const Job(
        id: 9,
        title: 'UI/UX Engineer',
        company: _company,
        location: 'Улаанбаатар',
        workload: 'gt_30',
      ),
    );
    when(() => jobs.company('mobicom')).thenAnswer(
      (_) async =>
          const CompanyProfile(name: 'Мобиком', email: 'hr@mobicom.mn'),
    );

    await pumpApp(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .push(Routes.applications);
    await tester.pumpAndSettle();
    expect(find.text('Анкет №5'), findsOneWidget);

    await tester.ensureVisible(find.text('Анкетын дэлгэрэнгүй харах'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Анкетын дэлгэрэнгүй харах'));
    await tester.pumpAndSettle();
    expect(find.text('Анкетын дэлгэрэнгүй'), findsOneWidget);
    expect(find.text('Улаанбаатар'), findsOneWidget);
    expect(find.text('Бүтэн цаг'), findsOneWidget);
    expect(find.text('№5'), findsOneWidget);
    expect(find.text('Хянаж байна'), findsOneWidget);
    expect(find.text('My_CV.pdf'), findsOneWidget);
    expect(find.text('Мотивацын захидал'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Хүний нөөцтэй холбогдох'), 200);
    expect(find.text('Явагдаж байна'), findsOneWidget);
  });

  testWidgets('a closed job still shows the application', (tester) async {
    final auth = await setUpApp();
    when(() => auth.hasSession).thenReturn(true);
    final applications = MockApplicationRepository();
    final jobs = MockJobsRepository();
    getIt
      ..unregister<ApplicationRepository>()
      ..registerSingleton<ApplicationRepository>(applications)
      ..unregister<JobsRepository>()
      ..registerSingleton<JobsRepository>(jobs);
    when(() => applications.get(5)).thenAnswer((_) async => _application);
    when(() => jobs.job(9)).thenThrow(Exception('404'));
    when(() => jobs.company('mobicom')).thenThrow(Exception('404'));

    await pumpApp(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .push(Routes.application(5));
    await tester.pumpAndSettle();
    expect(find.text('UI/UX Engineer'), findsOneWidget);
    expect(find.text('Байршил'), findsNothing);
    // No company contacts: no button to nowhere.
    expect(find.text('Хүний нөөцтэй холбогдох'), findsNothing);
  });
}
