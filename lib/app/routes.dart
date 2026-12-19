import '../features/interviews/domain/practice.dart';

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
  static const interviewPrep = '/interview-prep';
  static const practice = '/interview-prep/practice';
  static String practiceStart(PracticeKind kind) =>
      '$practice?kind=${kind.value}';
  static String practiceResume(int id) => '$practice?id=$id';
  static String practiceResult(int id) => '/interview-prep/result/$id';
  static String invitation(int id) => '/invitations/$id';
  static const applications = '/applications';
  static String application(int id) => '/applications/$id';

  static String job(int id) => '/job/$id';
  static String apply(int id) => '/job/$id/apply';

  static const settings = '/settings';
  static const language = '/settings/language';
  static const appearance = '/settings/appearance';
  static const personalInfo = '/settings/personal';
  static const phone = '/settings/phone';
  static const email = '/settings/email';
  static const emailCode = '/settings/email/code';
  static const changePassword = '/settings/password';
  static const exportData = '/settings/export';
  static const deleteAccount = '/settings/delete';
  static const deleteAccountConfirm = '/settings/delete/confirm';

  /// Reachable without a session.
  static const public = {signIn, signUp, verifyCode, resetPassword};
}
