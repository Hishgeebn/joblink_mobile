/// Build-time configuration.
abstract final class Env {
  /// Base URL of the Django API (no trailing slash).
  /// Override with: flutter run --dart-define=API_URL=http://10.0.2.2:8000
  static const apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://joblink-back.onrender.com',
  );
}
