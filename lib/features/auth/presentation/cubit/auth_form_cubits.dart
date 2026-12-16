import '../../../../core/bloc/submit_cubit.dart';
import '../../data/auth_repository.dart';
import '../../domain/auth_user.dart';

class SignInCubit extends SubmitCubit<AuthUser> {
  SignInCubit(this._repository);

  final AuthRepository _repository;

  Future<void> submit({required String email, required String password}) =>
      run(() => _repository.login(email: email, password: password));
}

/// The data is null when the user closed the Google prompt.
class GoogleSignInCubit extends SubmitCubit<AuthUser?> {
  GoogleSignInCubit(this._repository);

  final AuthRepository _repository;

  Future<void> submit() => run(_repository.loginWithGoogle);
}

class SignUpCubit extends SubmitCubit<AuthUser> {
  SignUpCubit(this._repository);

  final AuthRepository _repository;

  Future<void> submit({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) => run(
    () => _repository.register(
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
    ),
  );
}

/// Asks for a reset code; the data is the email it went to.
class RequestResetCubit extends SubmitCubit<String> {
  RequestResetCubit(this._repository);

  final AuthRepository _repository;

  Future<void> submit(String email) => run(() async {
    await _repository.requestPasswordReset(email);
    return email.trim();
  });
}

class VerifyCodeCubit extends SubmitCubit<ResetToken> {
  VerifyCodeCubit(this._repository, {required this.email});

  final AuthRepository _repository;
  final String email;

  Future<void> submit(String code) =>
      run(() => _repository.verifyResetCode(email: email, code: code));

  /// Errors here are ignored: the API answers the same either way.
  Future<void> resend() async {
    try {
      await _repository.requestPasswordReset(email);
    } catch (_) {}
  }
}

class ResetPasswordCubit extends SubmitCubit<void> {
  ResetPasswordCubit(this._repository, {required this.reset});

  final AuthRepository _repository;
  final ResetToken reset;

  Future<void> submit(String newPassword) =>
      run(() => _repository.confirmPasswordReset(reset, newPassword));
}
