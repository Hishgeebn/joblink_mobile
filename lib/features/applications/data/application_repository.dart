import '../../../core/network/api_client.dart';
import '../domain/application.dart';

class ApplicationRepository {
  ApplicationRepository(this._api);

  final ApiClient _api;

  /// The job seeker's own applications, newest first.
  Future<({List<Application> items, int count})> mine() async {
    final res = await _api.dio.get<Map<String, dynamic>>(
      'applications/',
      queryParameters: {'ordering': '-created_at', 'page_size': 100},
    );
    final data = res.data!;
    return (
      items: (data['results'] as List)
          .cast<Map<String, dynamic>>()
          .map(Application.fromJson)
          .toList(),
      count: data['count'] as int,
    );
  }

  /// One of the job seeker's own applications.
  Future<Application> get(int id) async {
    final res = await _api.dio.get<Map<String, dynamic>>('applications/$id/');
    return Application.fromJson(res.data!);
  }
}
