import '../../../core/network/api_client.dart';
import '../domain/interview.dart';

class InterviewRepository {
  InterviewRepository(this._api);

  final ApiClient _api;

  /// Newest first.
  Future<List<Interview>> mine() async {
    final res = await _api.dio.get<Map<String, dynamic>>(
      'interviews/',
      queryParameters: {'ordering': '-scheduled_at', 'page_size': 100},
    );
    return (res.data!['results'] as List)
        .cast<Map<String, dynamic>>()
        .map(Interview.fromJson)
        .toList();
  }

  Future<Interview> get(int id) async {
    final res = await _api.dio.get<Map<String, dynamic>>('interviews/$id/');
    return Interview.fromJson(res.data!);
  }

  Future<Interview> respond(
    int id,
    InterviewAnswer answer, {
    String note = '',
  }) async {
    final res = await _api.dio.post<Map<String, dynamic>>(
      'interviews/$id/respond/',
      data: {'response': answer.value, if (note.isNotEmpty) 'note': note},
    );
    return Interview.fromJson(res.data!);
  }
}
