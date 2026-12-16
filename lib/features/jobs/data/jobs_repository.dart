import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../domain/job.dart';
import '../domain/job_filters.dart';

typedef Page<T> = ({List<T> items, int count, bool hasMore});

class JobsRepository {
  JobsRepository(this._api);

  final ApiClient _api;

  Future<Page<MatchedJob>> recommended({
    JobFilters filters = const JobFilters(),
    int page = 1,
  }) async {
    final res = await _api.dio.get<Map<String, dynamic>>(
      'jobs/recommended/',
      queryParameters: {...filters.toQuery(), 'page': page},
      options: Options(listFormat: ListFormat.multi),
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
}
