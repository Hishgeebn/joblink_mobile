import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../domain/job.dart';
import '../domain/job_filters.dart';
import '../../../core/l10n/tr.dart';

typedef Page<T> = ({List<T> items, int count, bool hasMore});

/// How the search sorts: by fit (the recommendations), newest, or pay.
enum JobSort {
  match('AI тохирлоор'),
  newest('Шинэ эхэндээ'),
  pay('Цалин өндөр');

  const JobSort(this._label);
  final String _label;
  String get label => tr(_label);
}

/// A job in a list, with its fit when the list is sorted by it.
class JobHit {
  const JobHit(this.job, {this.score});

  final Job job;
  final int? score;

  JobHit withJob(Job j) => JobHit(j, score: score);
}

class JobsRepository {
  JobsRepository(this._api);

  final ApiClient _api;

  Dio get _dio => _api.dio;

  static final _multi = Options(listFormat: ListFormat.multi);

  Future<Page<MatchedJob>> recommended({
    JobFilters filters = const JobFilters(),
    String search = '',
    int page = 1,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'jobs/recommended/',
      queryParameters: {
        ...filters.toQuery(),
        if (search.isNotEmpty) 'search': search,
        'page': page,
      },
      options: _multi,
    );
    final data = res.data!;
    return (
      items: (data['results'] as List)
          .cast<Map<String, dynamic>>()
          .map(MatchedJob.fromJson)
          .toList(),
      count: data['count'] as int,
      hasMore: data['next'] != null,
    );
  }

  /// The job search: text, filters and sort.
  Future<Page<JobHit>> search({
    String query = '',
    JobFilters filters = const JobFilters(),
    JobSort sort = JobSort.match,
    int page = 1,
  }) async {
    if (sort == JobSort.match) {
      final p = await recommended(filters: filters, search: query, page: page);
      return (
        items: [for (final m in p.items) JobHit(m.job, score: m.score)],
        count: p.count,
        hasMore: p.hasMore,
      );
    }
    final res = await _dio.get<Map<String, dynamic>>(
      'jobs/',
      queryParameters: {
        ...filters.toQuery(),
        if (query.isNotEmpty) 'search': query,
        'ordering': sort == JobSort.pay ? '-budget' : '-published_at',
        'page': page,
      },
      options: _multi,
    );
    final data = res.data!;
    return (
      items: [
        for (final j in (data['results'] as List).cast<Map<String, dynamic>>())
          JobHit(Job.fromJson(j)),
      ],
      count: data['count'] as int,
      hasMore: data['next'] != null,
    );
  }

  Future<Job> job(int id) async =>
      Job.fromJson((await _dio.get<Map<String, dynamic>>('jobs/$id/')).data!);

  Future<CompanyProfile> company(String slug) async => CompanyProfile.fromJson(
    (await _dio.get<Map<String, dynamic>>('companies/$slug/')).data!,
  );

  Future<void> setSaved(int jobId, bool saved) => saved
      ? _dio.post<void>('jobs/$jobId/save/')
      : _dio.delete<void>('jobs/$jobId/save/');

  Future<Page<Job>> saved({int page = 1}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'jobs/saved/',
      queryParameters: {'page': page},
    );
    final data = res.data!;
    return (
      items: (data['results'] as List)
          .cast<Map<String, dynamic>>()
          .map(Job.fromJson)
          .toList(),
      count: data['count'] as int,
      hasMore: data['next'] != null,
    );
  }

  /// Tells the platform admins something is wrong with the job ad.
  Future<void> report(
    int jobId, {
    required String reason,
    String comment = '',
  }) => _dio.post<void>(
    'jobs/$jobId/report/',
    data: {
      'reason': reason,
      if (comment.trim().isNotEmpty) 'comment': comment.trim(),
    },
  );

  /// Applies with the profile (CV and any uploaded file go along).
  Future<void> apply(int jobId) =>
      _dio.post<void>('applications/', data: {'job_id': jobId});

  /// Ids of jobs the user has applied to (not withdrawn).
  Future<Set<int>> appliedJobIds() async {
    final res = await _dio.get<Map<String, dynamic>>(
      'applications/',
      queryParameters: {'page_size': 100},
    );
    return {
      for (final a
          in (res.data!['results'] as List).cast<Map<String, dynamic>>())
        if (a['status'] != 'withdrawn')
          (a['job'] as Map<String, dynamic>)['id'] as int,
    };
  }
}
