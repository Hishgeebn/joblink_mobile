import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../domain/cv_data.dart';

/// Reads and fills in the job seeker's profile for the CV screens.
class CvRepository {
  CvRepository(this._api);

  final ApiClient _api;

  Dio get _dio => _api.dio;

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<CvData> load() async {
    final (user, profile) = await (
      _dio.get<Map<String, dynamic>>('auth/me/'),
      _dio.get<Map<String, dynamic>>('profiles/me/'),
    ).wait;
    final u = user.data!;
    final p = profile.data!;
    List<Map<String, dynamic>> list(String key) =>
        (p[key] as List? ?? const []).cast<Map<String, dynamic>>();
    return CvData(
      firstName: u['first_name'] as String? ?? '',
      lastName: u['last_name'] as String? ?? '',
      email: u['email'] as String? ?? '',
      phone: u['phone'] as String? ?? '',
      location: p['location'] as String? ?? '',
      headline: p['headline'] as String? ?? '',
      bio: p['bio'] as String? ?? '',
      experience: list('experience').map(CvExperience.fromJson).toList(),
      education: list('education').map(CvEducation.fromJson).toList(),
      skills: (p['skills'] as List? ?? const []).cast<String>(),
      achievementCount: list('achievements').length,
      resumeUrl: p['resume'] as String?,
    );
  }

  Future<void> saveName({
    required String firstName,
    required String lastName,
  }) => _dio.patch<void>(
    'auth/me/',
    data: {'first_name': firstName, 'last_name': lastName},
  );

  Future<void> saveContact({
    required String phone,
    required String location,
  }) async {
    await _dio.patch<void>('auth/me/', data: {'phone': phone});
    await _dio.patch<void>('profiles/me/', data: {'location': location});
  }

  Future<void> saveHeadline(String headline) =>
      _dio.patch<void>('profiles/me/', data: {'headline': headline});

  Future<void> addExperience(CvExperience e) => _dio.post<void>(
    'profiles/me/experience/',
    data: {
      'title': e.title,
      'company': e.company,
      'start_date': _date(e.start),
      'end_date': e.isCurrent || e.end == null ? null : _date(e.end!),
      'is_current': e.isCurrent,
    },
  );

  Future<void> addEducation(CvEducation e) => _dio.post<void>(
    'profiles/me/education/',
    data: {
      'school': e.school,
      'field_of_study': e.fieldOfStudy,
      if (e.endYear != null) 'end_year': e.endYear,
    },
  );

  /// Replaces the profile's skills.
  Future<void> saveSkills(List<String> skills) =>
      _dio.patch<void>('profiles/me/', data: {'skills': skills});

  Future<void> uploadResume({
    required String path,
    required String fileName,
  }) async {
    final form = FormData.fromMap({
      'resume': await MultipartFile.fromFile(path, filename: fileName),
    });
    await _dio.patch<void>('profiles/me/', data: form);
  }

  /// One page of recommended jobs and the total count.
  Future<({List<RecommendedJob> jobs, int count, bool hasMore})> recommended({
    int page = 1,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'jobs/recommended/',
      queryParameters: {'page': page},
    );
    final data = res.data!;
    return (
      jobs: (data['results'] as List)
          .cast<Map<String, dynamic>>()
          .map(RecommendedJob.fromJson)
          .toList(),
      count: data['count'] as int,
      hasMore: data['next'] != null,
    );
  }
}
