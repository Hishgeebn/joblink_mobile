import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/token_storage.dart';
import '../../auth/domain/auth_user.dart';

/// The signed-in user's own account: details, email, password, data, deletion.
class ProfileRepository {
  ProfileRepository(this._api, this._tokens);

  final ApiClient _api;
  final TokenStorage _tokens;

  Dio get _dio => _api.dio;

  Future<AuthUser> _me(Response<Map<String, dynamic>> res) async =>
      AuthUser.fromJson(res.data!);

  /// [gender] is optional ('' = not given); the API keeps it from employers.
  Future<AuthUser> savePersonal({
    required String firstName,
    required String lastName,
    required String location,
    String gender = '',
  }) async {
    await _dio.patch<void>(
      'profiles/me/',
      data: {'location': location, 'gender': gender},
    );
    return _me(
      await _dio.patch<Map<String, dynamic>>(
        'auth/me/',
        data: {'first_name': firstName, 'last_name': lastName},
      ),
    );
  }

  /// The personal details kept on the job seeker's profile.
  Future<({String location, String gender})> personal() async {
    final res = await _dio.get<Map<String, dynamic>>('profiles/me/');
    return (
      location: res.data!['location'] as String? ?? '',
      gender: res.data!['gender'] as String? ?? '',
    );
  }

  Future<AuthUser> savePhone(String phone) async => _me(
    await _dio.patch<Map<String, dynamic>>('auth/me/', data: {'phone': phone}),
  );

  /// The job seeker's photo lives on the profile; returns the refreshed user.
  /// Sent as bytes so it works on the web too.
  Future<AuthUser> uploadPhoto(XFile image) async {
    final form = FormData.fromMap({
      'avatar': MultipartFile.fromBytes(
        await image.readAsBytes(),
        filename: image.name,
      ),
    });
    await _dio.patch<void>('profiles/me/', data: form);
    return _me(await _dio.get<Map<String, dynamic>>('auth/me/'));
  }

  /// Sends a 6-digit code to [newEmail].
  Future<void> requestEmailChange({
    required String newEmail,
    required String password,
  }) => _dio.post<void>(
    'auth/email/change/',
    data: {'new_email': newEmail.trim(), 'password': password},
  );

  Future<AuthUser> confirmEmailChange(String code) async => _me(
    await _dio.post<Map<String, dynamic>>(
      'auth/email/change/confirm/',
      data: {'code': code},
    ),
  );

  /// The API logs out other sessions and returns fresh tokens for this one.
  Future<void> changePassword({
    required String current,
    required String next,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'auth/password/change/',
      data: {'old_password': current, 'new_password': next},
    );
    await _tokens.save(
      access: res.data!['access'] as String,
      refresh: res.data!['refresh'] as String?,
    );
  }

  /// Downloads the data export as an in-memory PDF named [name], ready for
  /// share_plus (which saves it to a file on phones, or downloads it on the
  /// web when the browser can't share files).
  Future<XFile> exportPdf({String name = 'monday-data.pdf'}) async {
    final res = await _dio.get<List<int>>(
      'auth/me/export/',
      options: Options(responseType: ResponseType.bytes),
    );
    return XFile.fromData(
      Uint8List.fromList(res.data!),
      mimeType: 'application/pdf',
      name: name,
    );
  }

  /// Deletes the account. [password] for accounts with one, else [confirm]
  /// (the email).
  Future<void> deleteAccount({
    String password = '',
    String confirm = '',
    String reason = '',
  }) async {
    await _dio.delete<void>(
      'auth/me/',
      data: {
        'password': password,
        'confirm': confirm,
        if (reason.isNotEmpty) 'reason': reason,
      },
    );
    await _tokens.clear();
  }
}
