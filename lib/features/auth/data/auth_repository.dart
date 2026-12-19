import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/token_storage.dart';
import '../domain/auth_user.dart';
import 'google_auth_service.dart';

/// Talks to `/api/auth/` and keeps the tokens.
class AuthRepository {
  AuthRepository(this._api, this._tokens, this._google);

  final ApiClient _api;
  final TokenStorage _tokens;
  final GoogleAuthService _google;

  Dio get _dio => _api.dio;

  bool get hasSession => _tokens.hasSession;

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'auth/login/',
      data: {'email': email.trim(), 'password': password},
      options: noAuth,
    );
    return _startSession(res.data!);
  }

  /// The mobile app is for job seekers, so new accounts are seekers.
  Future<AuthUser> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'auth/register/',
      data: {
        'email': email.trim(),
        'password': password,
        'role': 'seeker',
        'first_name': firstName.trim(),
        'last_name': lastName.trim(),
      },
      options: noAuth,
    );
    return _startSession(res.data!);
  }

  /// Signs in, or signs up as a job seeker, with a Google account.
  /// Null if the user closed the Google prompt.
  Future<AuthUser?> loginWithGoogle() async {
    final idToken = await _google.idToken();
    if (idToken == null) return null;
    final res = await _dio.post<Map<String, dynamic>>(
      'auth/google/',
      data: {'id_token': idToken},
      options: noAuth,
    );
    return _startSession(res.data!);
  }

  Future<AuthUser> me() async {
    final res = await _dio.get<Map<String, dynamic>>('auth/me/');
    return AuthUser.fromJson(res.data!);
  }

  Future<void> logout() async {
    final refresh = _tokens.refresh;
    await _tokens.clear();
    await _google.signOut();
    if (refresh == null) return;
    try {
      await _dio.post<void>(
        'auth/logout/',
        data: {'refresh': refresh},
        options: noAuth,
      );
    } on DioException {
      // Already logged out locally; an expired token is fine.
    }
  }

  /// Emails a 6-digit code. The API answers the same whether or not the
  /// account exists, and sends nothing new within a minute.
  Future<void> requestPasswordReset(String email) => _dio.post<void>(
    'auth/password/reset/',
    data: {'email': email.trim()},
    options: noAuth,
  );

  Future<ResetToken> verifyResetCode({
    required String email,
    required String code,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'auth/password/reset/verify/',
      data: {'email': email.trim(), 'code': code},
      options: noAuth,
    );
    return ResetToken(
      uid: res.data!['uid'] as String,
      token: res.data!['token'] as String,
    );
  }

  Future<void> confirmPasswordReset(ResetToken reset, String newPassword) =>
      _dio.post<void>(
        'auth/password/reset/confirm/',
        data: {
          'uid': reset.uid,
          'token': reset.token,
          'new_password': newPassword,
        },
        options: noAuth,
      );

  Future<AuthUser> _startSession(Map<String, dynamic> data) async {
    // Platform admins with two-factor sign-in get a code challenge instead of
    // tokens; the app has no screen for that, so say so plainly.
    if (data['two_factor'] == true) {
      throw const ApiException('Энэ бүртгэлээр вэб хуудсаар нэвтэрнэ үү.');
    }
    await _tokens.save(
      access: data['access'] as String,
      refresh: data['refresh'] as String,
    );
    return AuthUser.fromJson(data['user'] as Map<String, dynamic>);
  }
}
