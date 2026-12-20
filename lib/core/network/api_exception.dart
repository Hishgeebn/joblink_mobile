import 'package:dio/dio.dart';

import '../l10n/tr.dart';

/// An API or network failure with a message to show the user, in the app's
/// language (the tables below are Mongolian; [tr] translates them).
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  static const _network =
      'Сервертэй холбогдож чадсангүй. Интернэт холболтоо шалгана уу.';
  static const _unknown = 'Алдаа гарлаа. Дахин оролдоно уу.';

  factory ApiException.from(Object error) {
    if (error is ApiException) return error;
    if (error is! DioException) return ApiException(tr(_unknown));

    final response = error.response;
    if (response == null) return ApiException(tr(_network));

    final status = response.statusCode;
    final raw = _firstMessage(response.data);
    if (raw == null) return ApiException(tr(_unknown), statusCode: status);
    return ApiException(tr(_translate(raw)), statusCode: status);
  }

  /// DRF errors are `{"detail": "..."}` or `{"field": ["..."]}`.
  static String? _firstMessage(Object? data) {
    if (data is String) return data.isEmpty ? null : data;
    if (data is List && data.isNotEmpty) return _firstMessage(data.first);
    if (data is Map) {
      if (data['detail'] != null) return _firstMessage(data['detail']);
      for (final value in data.values) {
        final message = _firstMessage(value);
        if (message != null) return message;
      }
    }
    return null;
  }

  // Same wording as the web app (pwa/src/lib/server/jobs.ts).
  static const _messages = <(Pattern, String)>[
    ('No active account', 'Имэйл эсвэл нууц үг буруу байна.'),
    (
      'HR users and admins sign in on the website',
      'Энэ апп зөвхөн ажил хайгчдад зориулагдсан. Байгууллагын бүртгэлээр вэб хуудсаар нэвтэрнэ үү.',
    ),
    (
      'Too many wrong passwords',
      'Олон удаа буруу оруулсан тул түр хүлээгээд дахин оролдоно уу.',
    ),
    ('Invalid or expired code', 'Код буруу эсвэл хугацаа нь дууссан байна.'),
    (
      'Invalid or expired reset link',
      'Холбоос хүчингүй эсвэл хугацаа нь дууссан байна.',
    ),
    ('Invalid reset link', 'Холбоос хүчингүй эсвэл хугацаа нь дууссан байна.'),
    ('too short', 'Нууц үг хэт богино байна (хамгийн багадаа 8 тэмдэгт).'),
    ('too common', 'Хэт энгийн нууц үг байна.'),
    ('entirely numeric', 'Зөвхөн тооноос бүрдсэн нууц үг байж болохгүй.'),
    ('too similar', 'Нууц үг таны мэдээлэлтэй хэт төстэй байна.'),
    ('already exists', 'Энэ имэйлтэй хэрэглэгч бүртгэлтэй байна.'),
    ('valid email', 'Имэйл хаяг буруу байна.'),
    ('At most 15 skills', 'Хамгийн ихдээ 15 ур чадвар.'),
    (
      'Required unless this is your current position',
      'Дууссан огноо оруулна уу (эсвэл «Одоо ажиллаж байна» сонгоно уу).',
    ),
    ('Must be after start', 'Эхэлсэн огнооноос хойш байх ёстой.'),
    ('File too large', 'Файл хэт том байна (хамгийн ихдээ 5 MB).'),
    ('Allowed extensions', 'Зөвхөн PDF, DOC, DOCX файл оруулна уу.'),
    ('Password is incorrect', 'Нууц үг буруу байна.'),
    (
      'Type your email to confirm',
      'Баталгаажуулахын тулд и-мэйлээ зөв бичнэ үү.',
    ),
    ('Set a password first', 'Эхлээд нууц үг тохируулна уу.'),
    ('already your email', 'Энэ таны одоогийн и-мэйл байна.'),
    ('Old password is incorrect', 'Одоогийн нууц үг буруу байна.'),
    (
      'Google sign-in is not set up',
      'Google-ээр нэвтрэх тохиргоо хийгдээгүй байна.',
    ),
    (
      'Invalid Google token',
      'Google-ээр нэвтэрч чадсангүй. Дахин оролдоно уу.',
    ),
    (
      "Google hasn't verified",
      'Google бүртгэлийн и-мэйл баталгаажаагүй байна.',
    ),
    (
      'Admins sign in with their password',
      'Админ эрхтэй бүртгэл нууц үгээрээ нэвтэрнэ.',
    ),
    ('account is disabled', 'Энэ бүртгэл идэвхгүй болсон байна.'),
  ];

  static final _cyrillic = RegExp('[\u0400-\u04FF]');

  static String _translate(String raw) {
    // The API already words some errors in Mongolian (job reports).
    if (_cyrillic.hasMatch(raw)) return raw;
    final lower = raw.toLowerCase();
    for (final (pattern, message) in _messages) {
      if (lower.contains(pattern.toString().toLowerCase())) return message;
    }
    return _unknown;
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}
