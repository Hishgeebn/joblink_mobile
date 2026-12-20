import '../l10n/tr.dart';

/// Form field validators with Mongolian messages.
abstract final class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return tr('И-мэйл хаягаа оруулна уу.');
    if (!_email.hasMatch(v)) return tr('И-мэйл хаяг буруу байна.');
    return null;
  }

  static String? Function(String?) required(String message) =>
      (value) => (value?.trim().isEmpty ?? true) ? message : null;

  static String? password(String? value) =>
      (value?.isEmpty ?? true) ? tr('Нууц үгээ оруулна уу.') : null;
}

/// The password rules shown on the change-password card.
abstract final class PasswordRules {
  static bool longEnough(String v) => v.length >= 8;

  static bool mixedCase(String v) =>
      RegExp(r'\p{Lu}', unicode: true).hasMatch(v) &&
      RegExp(r'\p{Ll}', unicode: true).hasMatch(v);

  static bool hasDigit(String v) => RegExp(r'\d').hasMatch(v);

  static bool all(String v) => longEnough(v) && mixedCase(v) && hasDigit(v);
}
