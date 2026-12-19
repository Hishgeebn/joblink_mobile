import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:joblink/app/routes.dart';
import 'package:joblink/core/di/injection.dart';
import 'package:joblink/core/utils/formatters.dart';
import 'package:joblink/features/applications/domain/application.dart';
import 'package:joblink/features/interviews/data/interview_repository.dart';
import 'package:joblink/features/interviews/domain/interview.dart';
import 'package:joblink/features/jobs/domain/job.dart';
import 'package:joblink/features/jobs/domain/job_filters.dart';

import '../helpers.dart';

class MockInterviewRepository extends Mock implements InterviewRepository {}

Application _app(String status) => Application(
  id: 1,
  jobTitle: 'Designer',
  company: const Company(id: 1, name: 'Acme'),
  status: status,
  createdAt: DateTime(2026, 12),
);

void main() {
  setUpAll(() => registerFallbackValue(InterviewAnswer.accepted));

  test('application timeline follows the status', () {
    // New: sent, but HR hasn't started yet.
    expect(_app('new').steps.map((s) => s.state), [
      ProgressState.done,
      ProgressState.waiting,
      ProgressState.waiting,
      ProgressState.waiting,
      ProgressState.waiting,
    ]);
    expect(_app('reviewing').steps[1].state, ProgressState.current);
    expect(_app('interview').steps[3].state, ProgressState.current);
    final hired = _app('hired').steps;
    expect(hired.every((s) => s.state == ProgressState.done), isTrue);
    expect(hired.last.caption, 'Ажилд авсан');
    expect(_app('new').seen, isFalse);
    expect(_app('reviewing').seen, isTrue);
  });

  test('filters become the API query', () {
    const f = JobFilters(
      categories: {'it_networking'},
      salaryMin: 1500000,
      salaryMax: salaryCeiling,
      place: remoteChip,
      workload: 'gt_30',
    );
    expect(f.toQuery(), {
      'category': ['it_networking'],
      'salary_min': 1500000,
      'location_type': 'remote',
      'workload': 'gt_30',
    });
    expect(const JobFilters(place: 'Дархан').toQuery(), {'location': 'Дархан'});
    expect(const JobFilters().isEmpty, isTrue);
  });

  test('money reads like the design', () {
    expect(Fmt.money(3500000), '3.5 сая ₮');
    expect(Fmt.money(4000000), '4 сая ₮');
    expect(Fmt.money(850000), '₮850,000');
  });

  testWidgets(
    'answering an invitation: reschedule needs a note, then the dialog',
    (tester) async {
      final auth = await setUpApp();
      when(() => auth.hasSession).thenReturn(true);
      final repo = MockInterviewRepository();
      getIt
        ..unregister<InterviewRepository>()
        ..registerSingleton<InterviewRepository>(repo);
      final interview = Interview(
        id: 7,
        jobTitle: 'Бүтээгдэхүүний дизайнер',
        company: const Company(id: 1, name: 'Мобиком'),
        scheduledAt: DateTime.now().add(const Duration(days: 2)),
        mode: 'onsite',
        status: 'scheduled',
        location: 'Төв оффис',
      );
      when(() => repo.get(7)).thenAnswer((_) async => interview);
      when(
        () => repo.respond(7, InterviewAnswer.reschedule, note: 'Пүрэв 14:00'),
      ).thenAnswer(
        (_) async => Interview(
          id: 7,
          jobTitle: interview.jobTitle,
          company: interview.company,
          scheduledAt: interview.scheduledAt,
          mode: 'onsite',
          status: 'scheduled',
          answer: InterviewAnswer.reschedule,
        ),
      );

      await pumpApp(tester);
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .push(Routes.invitation(7));
      await tester.pumpAndSettle();
      expect(find.text('Төв оффис'), findsOneWidget);
      expect(find.text('Шинэ урилга'), findsOneWidget);

      await tester.tap(find.text('Өөр цаг товлох хүсэлт илгээх'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Хүсэлт илгээх'));
      await tester.tap(find.text('Хүсэлт илгээх'));
      await tester.pumpAndSettle();
      expect(find.text('Танд тохирох өдөр, цагаа бичнэ үү.'), findsOneWidget);
      verifyNever(() => repo.respond(any(), any(), note: any(named: 'note')));

      await tester.enterText(find.byType(TextField), 'Пүрэв 14:00');
      await tester.ensureVisible(find.text('Хүсэлт илгээх'));
      await tester.tap(find.text('Хүсэлт илгээх'));
      await tester.pumpAndSettle();
      expect(find.text('Хүсэлт илгээгдлээ'), findsOneWidget);
      await tester.tap(find.text('Дуусгах'));
      await tester.pumpAndSettle();
      expect(find.text('Урилгын дэлгэрэнгүй'), findsNothing);
    },
  );

  testWidgets('invitation cards show the job place, work type, pay and date', (
    tester,
  ) async {
    final auth = await setUpApp();
    when(() => auth.hasSession).thenReturn(true);
    final repo = MockInterviewRepository();
    getIt
      ..unregister<InterviewRepository>()
      ..registerSingleton<InterviewRepository>(repo);
    final at = DateTime.now().add(const Duration(days: 2));
    final interview = Interview.fromJson({
      'id': 7,
      'job': {
        'id': 3,
        'title': 'Бүтээгдэхүүний дизайнер',
        'status': 'open',
        'company': {'id': 1, 'name': 'Мобиком'},
        'location': 'Улаанбаатар',
        'location_type': 'onsite',
        'workload': 'gt_30',
        'job_type': 'fixed',
        'budget': '3500000.00',
      },
      'scheduled_at': at.toUtc().toIso8601String(),
      'mode': 'onsite',
      'status': 'scheduled',
      'location': 'Төв оффис',
    });
    when(repo.mine).thenAnswer((_) async => [interview]);
    when(() => repo.get(7)).thenAnswer((_) async => interview);

    await pumpApp(tester);
    tester.view.physicalSize = const Size(390, 1400) * 3;
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .push(Routes.invitations);
    await tester.pumpAndSettle();
    expect(find.text('Улаанбаатар'), findsOneWidget);
    expect(find.text('Бүтэн цаг'), findsOneWidget);
    expect(find.text('3.5 сая ₮'), findsOneWidget);
    expect(find.text('${Fmt.date(at)} · ${Fmt.time(at)}'), findsOneWidget);

    await tester.tap(find.text('Урилга харах'));
    await tester.pumpAndSettle();
    expect(find.text('Улаанбаатар'), findsOneWidget);
    expect(find.text('3.5 сая ₮'), findsOneWidget);
    expect(find.text('Төв оффис'), findsOneWidget);
  });
}
