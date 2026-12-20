import 'package:flutter_test/flutter_test.dart';
import 'package:joblink/core/l10n/app_language.dart';
import 'package:joblink/core/l10n/strings_en.dart';
import 'package:joblink/core/l10n/strings_zh.dart';
import 'package:joblink/core/l10n/tr.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _placeholder = RegExp(r'\{\d\}');
Set<String> _placeholders(String s) =>
    _placeholder.allMatches(s).map((m) => m[0]!).toSet();

void main() {
  tearDown(() => AppLanguage.current = AppLanguage.mn);

  test('English and Chinese cover the same text, with the same values', () {
    expect(stringsZh.keys.toSet(), stringsEn.keys.toSet());
    for (final key in stringsEn.keys) {
      expect(_placeholders(stringsEn[key]!), _placeholders(key), reason: key);
      expect(_placeholders(stringsZh[key]!), _placeholders(key), reason: key);
    }
  });

  test('tr translates, fills in values and falls back to Mongolian', () {
    expect(tr('Хадгалах'), 'Хадгалах');
    expect(tr('{0} хэл', [3]), '3 хэл');

    AppLanguage.current = AppLanguage.en;
    expect(tr('Хадгалах'), 'Save');
    expect(tr('{0} хэл', [3]), '3 languages');
    expect(tr('Орчуулгагүй текст'), 'Орчуулгагүй текст');

    AppLanguage.current = AppLanguage.zh;
    expect(tr('Хадгалах'), '保存');
  });

  test('the chosen language is remembered', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await LanguageCubit(prefs).use(AppLanguage.zh);
    expect(AppLanguage.current, AppLanguage.zh);

    AppLanguage.current = AppLanguage.mn;
    expect(LanguageCubit(prefs).state, AppLanguage.zh);
    expect(AppLanguage.current, AppLanguage.zh);
  });
}
