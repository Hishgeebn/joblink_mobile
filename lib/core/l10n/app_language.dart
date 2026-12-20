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

/// The user's language, kept on the device. The first time it follows the
/// phone's language if the app speaks it, otherwise Mongolian.
class LanguageCubit extends Cubit<AppLanguage> {
  LanguageCubit(this._prefs) : super(_read(_prefs)) {
    AppLanguage.current = state;
  }

  final SharedPreferences _prefs;
  static const _key = 'language';

  static AppLanguage _read(SharedPreferences prefs) {
    final saved = AppLanguage.values.asNameMap()[prefs.getString(_key)];
    if (saved != null) return saved;
    final device = WidgetsBinding.instance.platformDispatcher.locale;
    return AppLanguage.values.asNameMap()[device.languageCode] ??
        AppLanguage.mn;
  }

  Future<void> use(AppLanguage language) async {
    AppLanguage.current = language;
    emit(language);
    await _prefs.setString(_key, language.name);
  }
}
