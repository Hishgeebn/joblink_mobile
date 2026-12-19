import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:joblink/features/jobs/data/jobs_repository.dart';
import 'package:joblink/features/jobs/domain/job.dart';
import 'package:joblink/features/jobs/domain/job_filters.dart';
import 'package:joblink/features/jobs/presentation/cubit/job_detail_cubit.dart';
import 'package:joblink/features/jobs/presentation/cubit/job_search_cubit.dart';

class MockJobs extends Mock implements JobsRepository {}

const _company = Company(id: 1, name: 'Mobicom LLC', slug: '');
Job _job(int id, {bool saved = false}) =>
    Job(id: id, title: 'Job $id', company: _company, isSaved: saved);

Page<JobHit> _page(List<int> ids, {bool more = false}) => (
  items: [for (final id in ids) JobHit(_job(id), score: 80)],
  count: ids.length,
  hasMore: more,
);

void main() {
  setUpAll(() {
    registerFallbackValue(const JobFilters());
    registerFallbackValue(JobSort.match);
  });

  late MockJobs jobs;
  setUp(() => jobs = MockJobs());

  void whenSearch(Future<Page<JobHit>> Function(int page) answer) => when(
    () => jobs.search(
      query: any(named: 'query'),
      filters: any(named: 'filters'),
      sort: any(named: 'sort'),
      page: any(named: 'page'),
    ),
  ).thenAnswer((i) => answer(i.namedArguments[#page] as int));

  test('a page asked for before a refresh is dropped', () async {
    final slowPage2 = Completer<Page<JobHit>>();
    whenSearch(
      (page) => page == 1
          ? Future.value(_page([1, 2], more: true))
          : slowPage2.future,
    );
    final cubit = JobSearchCubit(jobs);
    await cubit.loadMore();
    final pending = cubit.loadMore(); // page 2, still out
    await cubit.search(); // same query: a refresh
    slowPage2.complete(_page([3]));
    await pending;
    expect(cubit.state.hits.map((h) => h.job.id), [1, 2]);
    expect(cubit.state.page, 1);
  });

  test('after a failed page, scrolling waits for retry', () async {
    var fail = true;
    whenSearch(
      (page) => page == 1
          ? Future.value(_page([1], more: true))
          : fail
          ? Future.error(Exception('down'))
          : Future.value(_page([2])),
    );
    final cubit = JobSearchCubit(jobs);
    await cubit.loadMore();
    await cubit.loadMore();
    expect(cubit.state.error, isNotNull);
    await cubit.loadMore(); // ignored
    verify(
      () => jobs.search(
        query: any(named: 'query'),
        filters: any(named: 'filters'),
        sort: any(named: 'sort'),
        page: 2,
      ),
    ).called(1);
    fail = false;
    await cubit.retry();
    expect(cubit.state.hits.map((h) => h.job.id), [1, 2]);
    expect(cubit.state.error, isNull);
  });

  test('a second bookmark tap waits for the first request', () async {
    whenSearch((_) => Future.value(_page([1])));
    final request = Completer<void>();
    when(() => jobs.setSaved(1, true)).thenAnswer((_) => request.future);
    final cubit = JobSearchCubit(jobs);
    await cubit.loadMore();
    final first = cubit.toggleSaved(1);
    await cubit.toggleSaved(1);
    request.complete();
    await first;
    expect(cubit.state.hits.single.job.isSaved, isTrue);
    verify(() => jobs.setSaved(any(), any())).called(1);
  });

  test(
    'back from a job: picks up its bookmark, drops it once applied',
    () async {
      whenSearch((_) => Future.value(_page([1, 2])));
      final cubit = JobSearchCubit(jobs);
      await cubit.loadMore();

      when(() => jobs.job(1)).thenAnswer((_) async => _job(1, saved: true));
      when(jobs.appliedJobIds).thenAnswer((_) async => <int>{});
      await cubit.refreshJob(1);
      expect(cubit.state.hits.first.job.isSaved, isTrue);

      when(jobs.appliedJobIds).thenAnswer((_) async => {2});
      when(() => jobs.job(2)).thenAnswer((_) async => _job(2));
      await cubit.refreshJob(2);
      expect(cubit.state.hits.map((h) => h.job.id), [1]);
      expect(cubit.state.count, 1);
    },
  );

  test('the job page repaints its bookmark, and reverts on failure', () async {
    when(() => jobs.job(1)).thenAnswer((_) async => _job(1));
    when(jobs.appliedJobIds).thenAnswer((_) async => <int>{});
    final cubit = JobDetailCubit(jobs, 1);
    await cubit.load();
    final states = <bool>[];
    final sub = cubit.stream.listen((s) => states.add(s.job!.isSaved));

    when(() => jobs.setSaved(1, true)).thenAnswer((_) async {});
    await cubit.toggleSaved();
    when(() => jobs.setSaved(1, false))
        .thenAnswer((_) => Future.error(Exception('down')));
    await cubit.toggleSaved();
    await Future<void>.delayed(Duration.zero);
    expect(states, [true, false, true]);
    await sub.cancel();
  });

  test('saving keeps the deadline', () {
    final job = Job(
      id: 1,
      title: 'x',
      company: _company,
      deadline: DateTime(2030),
      skills: const ['Figma'],
    );
    final saved = job.withSaved(true);
    expect(saved.deadline, DateTime(2030));
    expect(saved.skills, ['Figma']);
    expect(saved == job, isFalse);
  });
}
