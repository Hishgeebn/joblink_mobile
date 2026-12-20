import 'package:dio/dio.dart';

import '../config/env.dart';
import '../l10n/app_language.dart';
import 'token_storage.dart';

/// Dio set up for the Monday API: adds the access token and, on a 401,
/// refreshes it once and retries. Calls [onSessionExpired] when the refresh
/// token no longer works.
class ApiClient {
  ApiClient(this._tokens, {required this.onSessionExpired})
    : dio = Dio(_options) {
    dio.interceptors.add(
      QueuedInterceptorsWrapper(onRequest: _onRequest, onError: _onError),
    );
  }

  final TokenStorage _tokens;
  final void Function() onSessionExpired;
  final Dio dio;

  // The free Render instance can take ~50 s to wake up.
  static final _options = BaseOptions(
    baseUrl: '${Env.apiUrl}/api/',
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 60),
    contentType: Headers.jsonContentType,
  );

  void _onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // The API translates jobs, companies and notifications written in another
    // language into this one (see the API's translation app).
    options.headers['X-Translate-To'] = AppLanguage.current.code;
    final access = _tokens.access;
    if (access != null && options.extra['auth'] != false) {
      options.headers['Authorization'] = 'Bearer $access';
    }
    handler.next(options);
  }

  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final request = error.requestOptions;
    final refresh = _tokens.refresh;
    final canRetry =
        error.response?.statusCode == 401 &&
        refresh != null &&
        request.extra['auth'] != false &&
        request.extra['retried'] != true;
    if (!canRetry) return handler.next(error);

    try {
      final response = await Dio(_options).post<Map<String, dynamic>>(
        'auth/token/refresh/',
        data: {'refresh': refresh},
      );
      final data = response.data!;
      await _tokens.save(
        access: data['access'] as String,
        refresh: data['refresh'] as String?,
      );
      request
        ..extra['retried'] = true
        ..headers['Authorization'] = 'Bearer ${data['access']}';
      handler.resolve(await dio.fetch(request));
    } on DioException {
      await _tokens.clear();
      onSessionExpired();
      handler.next(error);
    }
  }
}

/// Request options for endpoints that must not carry or refresh a token.
final noAuth = Options(extra: {'auth': false});
