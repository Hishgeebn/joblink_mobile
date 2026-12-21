/// Build-time configuration, set with --dart-define.
abstract final class Env {
  /// Base URL of the Django API (no trailing slash).
  /// Override with: flutter run --dart-define=API_URL=http://10.0.2.2:8000
  /// Empty (the web build on Vercel): the site's own address, which passes
  /// /api and /media on to the API (vercel.json), so the browser stays on https.
  static String get apiUrl => _apiUrl.isEmpty ? Uri.base.origin : _apiUrl;

  static const _apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://joblink-back.onrender.com',
  );

  /// Google OAuth *web* client ID: Google issues the ID token for it, and the
  /// API must list it in GOOGLE_CLIENT_IDS. Empty turns the Google button off.
  static const googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  /// Google OAuth iOS client ID (iOS only).
  static const googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );
}
