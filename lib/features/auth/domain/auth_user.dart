import 'package:equatable/equatable.dart';

import '../../../core/config/env.dart';

/// A media path ("/media/...") as a full URL on the API, so images load.
String? _absolute(String? url) =>
    url != null && url.startsWith('/') ? '${Env.apiUrl}$url' : url;

class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.email,
    required this.role,
    this.firstName = '',
    this.lastName = '',
    this.phone = '',
    this.photo,
    this.hasPassword = true,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'] as int,
    email: json['email'] as String,
    role: json['role'] as String,
    firstName: json['first_name'] as String? ?? '',
    lastName: json['last_name'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    photo: _absolute(json['photo'] as String?),
    hasPassword: json['has_password'] as bool? ?? true,
  );

  AuthUser copyWith({
    String? email,
    String? firstName,
    String? lastName,
    String? phone,
    String? photo,
  }) => AuthUser(
    id: id,
    email: email ?? this.email,
    role: role,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    phone: phone ?? this.phone,
    photo: photo ?? this.photo,
    hasPassword: hasPassword,
  );

  final int id;
  final String email;
  final String role;
  final String firstName;
  final String lastName;
  final String phone;
  final String? photo;

  /// False for accounts made with Google until they set a password.
  final bool hasPassword;

  /// "А.Анужин": the surname's first letter and the given name.
  String get displayName =>
      [if (lastName.isNotEmpty) '${lastName[0]}.', firstName].join();

  @override
  List<Object?> get props => [
    id,
    email,
    role,
    firstName,
    lastName,
    phone,
    photo,
    hasPassword,
  ];
}

/// What password/reset/verify/ returns and password/reset/confirm/ takes.
class ResetToken extends Equatable {
  const ResetToken({required this.uid, required this.token});

  final String uid;
  final String token;

  @override
  List<Object?> get props => [uid, token];
}
