abstract final class Routes {
  static const onboarding = '/onboarding';
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const verifyCode = '/forgot-password/code';
  static const resetPassword = '/forgot-password/new';
  static const home = '/';

  /// Reachable without a session.
  static const public = {signIn, signUp, verifyCode, resetPassword};
}
