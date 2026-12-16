abstract final class Routes {
  static const onboarding = '/onboarding';
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const verifyCode = '/forgot-password/code';
  static const resetPassword = '/forgot-password/new';
  static const home = '/';
  static const cv = '/cv';
  static const cvChat = '/cv/chat';
  static const cvUpload = '/cv/upload';
  static const cvResult = '/cv/result';
  static const cvReady = '/cv/ready';
  static const recommendedJobs = '/jobs/recommended';

  /// Reachable without a session.
  static const public = {signIn, signUp, verifyCode, resetPassword};
}
