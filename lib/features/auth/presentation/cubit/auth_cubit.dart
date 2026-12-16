import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/auth_repository.dart';
import '../../domain/auth_user.dart';

enum AuthStatus { authenticated, unauthenticated }

class AuthState extends Equatable {
  const AuthState(this.status, [this.user]);

  final AuthStatus status;

  /// Null right after start-up until `me/` answers.
  final AuthUser? user;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  @override
  List<Object?> get props => [status, user];
}

/// App-wide session state; the router redirects on its changes.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository)
    : super(
        AuthState(
          _repository.hasSession
              ? AuthStatus.authenticated
              : AuthStatus.unauthenticated,
        ),
      );

  final AuthRepository _repository;

  /// Loads the signed-in user after start-up. A dead session ends up in
  /// [sessionExpired] through the API client.
  Future<void> loadUser() async {
    if (!state.isAuthenticated) return;
    try {
      final user = await _repository.me();
      if (state.isAuthenticated) {
        emit(AuthState(AuthStatus.authenticated, user));
      }
    } catch (_) {
      // Offline: keep the session and try again later.
    }
  }

  void signedIn(AuthUser user) =>
      emit(AuthState(AuthStatus.authenticated, user));

  Future<void> signOut() async {
    await _repository.logout();
    emit(const AuthState(AuthStatus.unauthenticated));
  }

  /// After the user edits their account.
  void updated(AuthUser user) {
    if (state.isAuthenticated) emit(AuthState(AuthStatus.authenticated, user));
  }

  void sessionExpired() => emit(const AuthState(AuthStatus.unauthenticated));
}
