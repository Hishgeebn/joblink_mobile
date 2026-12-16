import 'package:shared_preferences/shared_preferences.dart';

/// Remembers whether the user has finished onboarding.
class OnboardingRepository {
  OnboardingRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _key = 'onboarding_completed';

  bool get isCompleted => _prefs.getBool(_key) ?? false;

  Future<void> complete() => _prefs.setBool(_key, true);
}
