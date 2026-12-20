import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../../core/network/api_client.dart';
import '../domain/cv_analysis.dart';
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
      updatedAt: DateTime.tryParse(p['updated_at'] as String? ?? ''),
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

  /// The career direction (as the headline) and, when picked, the API's
  /// experience level (entry / intermediate / expert).
  Future<void> saveCareer(String headline, {String? experienceLevel}) =>
      _dio.patch<void>(
        'profiles/me/',
        data: {'headline': headline, 'experience_level': ?experienceLevel},
      );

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
      if (e.level.isNotEmpty) ...{
        'level': e.level,
        'degree': educationLevelsMn[e.level],
      },
      // The API requires a start year; the chat asks only the graduation
      // year, so it stands in for both (editable later in the profile).
      'start_year': e.endYear,
      'end_year': e.endYear,
    },
  );

  /// Replaces the profile's skills.
  Future<void> saveSkills(List<String> skills) =>
      _dio.patch<void>('profiles/me/', data: {'skills': skills});

  /// From the file's path on phones, from its bytes on the web (no paths).
  Future<void> uploadResume(XFile file) async {
    final form = FormData.fromMap({
      'resume': !kIsWeb
          ? await MultipartFile.fromFile(file.path, filename: file.name)
          : MultipartFile.fromBytes(
              await file.readAsBytes(),
              filename: file.name,
            ),
    });
    await _dio.patch<void>('profiles/me/', data: form);
  }

  /// The latest AI analysis of the current CV file, or null when there is
  /// none (never run, or another file was uploaded since).
  Future<CvAnalysis?> latestAnalysis() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        'profiles/me/cv-analysis/',
      );
      return CvAnalysis.fromJson(res.data!);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  /// Runs the AI analysis of the uploaded CV file. The AI takes up to
  /// ~25 s, and a sleeping Render instance ~50 s more to wake up.
  Future<CvAnalysis> analyze() async {
    final res = await _dio.post<Map<String, dynamic>>(
      'profiles/me/cv-analysis/',
      options: Options(receiveTimeout: const Duration(seconds: 100)),
    );
    return CvAnalysis.fromJson(res.data!);
  }

  /// Saves the picked suggestions to the profile.
  Future<CvAnalysis> applySuggestions(List<String> keys) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'profiles/me/cv-analysis/apply/',
      data: {'keys': keys},
    );
    return CvAnalysis.fromJson(res.data!);
  }
}
