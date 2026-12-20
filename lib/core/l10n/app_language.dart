import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The languages the app speaks. [code] goes to the API (`X-Translate-To`),
/// which translates jobs and companies written in another language.
enum AppLanguage {
  mn('mn'),
  en('en'),
  zh('zh');

  const AppLanguage(this.code);
  final String code;

  Locale get locale => Locale(code);

  /// The language now in use; [tr] reads it.
  static AppLanguage current = AppLanguage.mn;
}

/// The user's language, kept on the device. Mongolian until the user picks
/// another one.
class LanguageCubit extends Cubit<AppLanguage> {
  LanguageCubit(this._prefs) : super(_read(_prefs)) {
    AppLanguage.current = state;
  }

  final SharedPreferences _prefs;
  static const _key = 'language';

  static AppLanguage _read(SharedPreferences prefs) {
    return AppLanguage.values.asNameMap()[prefs.getString(_key)] ??
        AppLanguage.mn;
  }

  Future<void> use(AppLanguage language) async {
    AppLanguage.current = language;
    emit(language);
    await _prefs.setString(_key, language.name);
  }
}
