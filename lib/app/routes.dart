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

  // Tabs of the main shell
  static const jobs = '/jobs';
  static const saved = '/saved';
  static const notifications = '/notifications';
  static const profile = '/profile';

  static const createdCvs = '/cvs';
  static const invitations = '/invitations';
  static String invitation(int id) => '/invitations/$id';
  static const applications = '/applications';

  /// Reachable without a session.
  static const public = {signIn, signUp, verifyCode, resetPassword};
}
