import 'app_language.dart';
import 'strings_en.dart';
import 'strings_zh.dart';

/// The app's text in the language the user picked ([AppLanguage.current]).
///
/// The Mongolian text is the key: `tr('Хадгалах')` gives "Save" in English.
/// Text with values in it uses `{0}`, `{1}`… for them:
/// `tr('{0} хэл', [count])`. Missing translations fall back to Mongolian.
/// [labels] with each value translated, for the code → Mongolian label tables.
Map<K, String> trMap<K>(Map<K, String> labels) => {
  for (final e in labels.entries) e.key: tr(e.value),
};

String tr(String mn, [List<Object?> args = const []]) {
  final table = switch (AppLanguage.current) {
    AppLanguage.mn => null,
    AppLanguage.en => stringsEn,
    AppLanguage.zh => stringsZh,
  };
  var text = table?[mn] ?? mn;
  for (var i = 0; i < args.length; i++) {
    text = text.replaceAll('{$i}', '${args[i]}');
  }
  return text;
}
