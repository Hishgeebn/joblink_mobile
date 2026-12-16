import 'package:equatable/equatable.dart';

class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.email,
    required this.role,
    this.firstName = '',
    this.lastName = '',
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'] as int,
    email: json['email'] as String,
    role: json['role'] as String,
    firstName: json['first_name'] as String? ?? '',
    lastName: json['last_name'] as String? ?? '',
  );

  final int id;
  final String email;
  final String role;
  final String firstName;
  final String lastName;

  @override
  List<Object?> get props => [id, email, role, firstName, lastName];
}

/// What password/reset/verify/ returns and password/reset/confirm/ takes.
class ResetToken extends Equatable {
  const ResetToken({required this.uid, required this.token});

  final String uid;
  final String token;

  @override
  List<Object?> get props => [uid, token];
}
