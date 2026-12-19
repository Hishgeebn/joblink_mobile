import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../domain/practice.dart';

/// AI practice interviews (`/practice/sessions/`).
class PracticeRepository {
  PracticeRepository(this._api);

  final ApiClient _api;

  // Each step waits for the AI (a few seconds, up to ~25 s) and, on a free
  // Render instance, maybe a cold start too: give it longer than the default.
  static final _slow = Options(receiveTimeout: const Duration(seconds: 120));

  Future<PracticeSession> start(PracticeKind kind, {int? jobId}) =>
      _session('practice/sessions/', {'kind': kind.value, 'job_id': ?jobId});

  Future<PracticeSession> answer(int id, String answer) =>
      _session('practice/sessions/$id/answer/', {'answer': answer});

  Future<PracticeSession> finish(int id) =>
      _session('practice/sessions/$id/finish/', null);

  Future<PracticeSession> get(int id) async {
    final res = await _api.dio.get<Map<String, dynamic>>(
      'practice/sessions/$id/',
    );
    return PracticeSession.fromJson(res.data!);
  }

  /// The latest practice interviews, newest first.
  Future<List<PracticeSession>> mine() async {
    final res = await _api.dio.get<Map<String, dynamic>>(
      'practice/sessions/',
      queryParameters: {'page_size': 20},
    );
    return (res.data!['results'] as List)
        .cast<Map<String, dynamic>>()
        .map(PracticeSession.fromJson)
        .toList();
  }

  /// How many practice interviews the seeker finished.
  Future<int> finishedCount() async {
    final res = await _api.dio.get<Map<String, dynamic>>(
      'practice/sessions/',
      queryParameters: {'status': 'finished', 'page_size': 1},
    );
    return res.data!['count'] as int;
  }

  Future<PracticeSession> _session(String path, Object? data) async {
    final res = await _api.dio.post<Map<String, dynamic>>(
      path,
      data: data,
      options: _slow,
    );
    return PracticeSession.fromJson(res.data!);
  }
}
