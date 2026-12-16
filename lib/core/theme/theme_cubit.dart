import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_colors.dart';

class ThemeSettings extends Equatable {
  const ThemeSettings({this.dark = false, this.accent = AppAccent.purple});

  final bool dark;
  final AppAccent accent;

  @override
  List<Object?> get props => [dark, accent];
}

/// Light/dark and the accent colour, kept on the device.
class ThemeCubit extends Cubit<ThemeSettings> {
  ThemeCubit(this._prefs) : super(_read(_prefs)) {
    AppColors.use(dark: state.dark, accent: state.accent);
  }

  final SharedPreferences _prefs;
  static const _darkKey = 'theme_dark';
  static const _accentKey = 'theme_accent';

  static ThemeSettings _read(SharedPreferences p) => ThemeSettings(
    dark: p.getBool(_darkKey) ?? false,
    accent:
        AppAccent.values.asNameMap()[p.getString(_accentKey)] ??
        AppAccent.purple,
  );

  Future<void> apply(ThemeSettings settings) async {
    AppColors.use(dark: settings.dark, accent: settings.accent);
    emit(settings);
    await _prefs.setBool(_darkKey, settings.dark);
    await _prefs.setString(_accentKey, settings.accent.name);
  }
}
