import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/domain/auth_user.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/auth/presentation/pages/reset_password_page.dart';
import '../features/auth/presentation/pages/sign_in_page.dart';
import '../features/auth/presentation/pages/sign_up_page.dart';
import '../features/auth/presentation/pages/verify_code_page.dart';
import '../features/cv/domain/cv_chat.dart';
import '../features/cv/presentation/pages/cv_chat_page.dart';
import '../features/cv/presentation/pages/cv_ready_page.dart';
import '../features/cv/presentation/pages/cv_result_page.dart';
import '../features/cv/presentation/pages/cv_start_page.dart';
import '../features/cv/presentation/pages/cv_upload_page.dart';
import '../features/applications/presentation/pages/application_detail_page.dart';
import '../features/applications/presentation/pages/applications_page.dart';
import '../features/home/presentation/pages/created_cvs_page.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/interviews/presentation/pages/invitation_detail_page.dart';
import '../features/interviews/domain/practice.dart';
import '../features/interviews/presentation/pages/interview_prep_page.dart';
import '../features/interviews/presentation/pages/practice_page.dart';
import '../features/interviews/presentation/pages/practice_result_page.dart';
import '../features/interviews/presentation/pages/invitations_page.dart';
import '../features/jobs/domain/job.dart';
import '../features/jobs/presentation/pages/apply_page.dart';
import '../features/jobs/presentation/pages/job_detail_page.dart';
import '../features/jobs/presentation/pages/job_search_page.dart';
import '../features/jobs/presentation/pages/recommended_jobs_page.dart';
import '../features/notifications/presentation/pages/notifications_page.dart';
import '../features/profile/presentation/pages/appearance_page.dart';
import '../features/saved/presentation/pages/saved_jobs_page.dart';
import '../features/profile/presentation/pages/change_password_page.dart';
import '../features/profile/presentation/pages/contact_pages.dart';
import '../features/profile/presentation/pages/delete_account_pages.dart';
import '../features/profile/presentation/pages/export_page.dart';
import '../features/profile/presentation/pages/language_page.dart';
import '../features/profile/presentation/pages/personal_info_page.dart';
import '../features/profile/presentation/pages/settings_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import '../shared/widgets/app_bottom_nav.dart';
import '../features/onboarding/data/onboarding_repository.dart';
import '../features/onboarding/presentation/pages/onboarding_page.dart';
import 'routes.dart';

GoRouter createRouter({
  required OnboardingRepository onboarding,
  required AuthCubit auth,
}) {
  return GoRouter(
    initialLocation: Routes.home,
    refreshListenable: _StreamListenable(auth.stream),
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (!onboarding.isCompleted) {
        return location == Routes.onboarding ? null : Routes.onboarding;
      }
      final signedIn = auth.state.isAuthenticated;
      final public = Routes.public.contains(location);
      if (!signedIn && !public) return Routes.signIn;
      if (signedIn && (public || location == Routes.onboarding)) {
        return Routes.home;
      }
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => Scaffold(
          body: shell,
          bottomNavigationBar: AppBottomNav(shell: shell),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.home, builder: (_, _) => const HomePage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.jobs,
                builder: (_, _) => const JobSearchPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.saved,
                builder: (_, _) => const SavedJobsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.notifications,
                builder: (_, _) => const NotificationsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.profile,
                builder: (_, _) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.createdCvs,
        builder: (_, _) => const CreatedCvsPage(),
      ),
      GoRoute(
        path: Routes.interviewPrep,
        builder: (_, _) => const InterviewPrepPage(),
      ),
      GoRoute(
        path: Routes.practice,
        builder: (_, state) {
          final query = state.uri.queryParameters;
          final id = int.tryParse(query['id'] ?? '');
          return PracticePage(
            id: id,
            kind: id == null
                ? PracticeKind.parse(query['kind']) ?? PracticeKind.hr
                : null,
          );
        },
      ),
      GoRoute(
        path: '/interview-prep/result/:id',
        builder: (_, state) =>
            PracticeResultPage(id: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: Routes.invitations,
        builder: (_, _) => const InvitationsPage(),
      ),
      GoRoute(
        path: '/invitations/:id',
        builder: (_, state) =>
            InvitationDetailPage(id: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: Routes.applications,
        builder: (_, _) => const ApplicationsPage(),
      ),
      GoRoute(
        path: '/applications/:id',
        builder: (_, state) =>
            ApplicationDetailPage(id: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/job/:id',
        builder: (_, state) =>
            JobDetailPage(id: int.parse(state.pathParameters['id']!)),
        routes: [
          GoRoute(
            path: 'apply',
            redirect: (_, state) => state.extra is Job
                ? null
                : '/job/${state.pathParameters['id']}',
            builder: (_, state) => ApplyPage(job: state.extra! as Job),
          ),
        ],
      ),
      GoRoute(path: Routes.settings, builder: (_, _) => const SettingsPage()),
      GoRoute(path: Routes.language, builder: (_, _) => const LanguagePage()),
      GoRoute(
        path: Routes.appearance,
        builder: (_, _) => const AppearancePage(),
      ),
      GoRoute(
        path: Routes.personalInfo,
        builder: (_, _) => const PersonalInfoPage(),
      ),
      GoRoute(path: Routes.phone, builder: (_, _) => const PhonePage()),
      GoRoute(path: Routes.email, builder: (_, _) => const EmailPage()),
      GoRoute(
        path: Routes.emailCode,
        redirect: (_, state) => state.extra is String ? null : Routes.email,
        builder: (_, state) => EmailCodePage(email: state.extra! as String),
      ),
      GoRoute(
        path: Routes.changePassword,
        builder: (_, _) => const ChangePasswordPage(),
      ),
      GoRoute(path: Routes.exportData, builder: (_, _) => const ExportPage()),
      GoRoute(
        path: Routes.deleteAccount,
        builder: (_, _) => const DeleteAccountPage(),
      ),
      GoRoute(
        path: Routes.deleteAccountConfirm,
        builder: (_, state) =>
            DeleteAccountConfirmPage(reason: state.extra as String? ?? ''),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => const OnboardingPage(),
      ),
      GoRoute(path: Routes.cv, builder: (_, _) => const CvStartPage()),
      GoRoute(
        path: Routes.cvChat,
        builder: (_, state) => CvChatPage(steps: state.extra as List<CvStep>?),
      ),
      GoRoute(path: Routes.cvUpload, builder: (_, _) => const CvUploadPage()),
      GoRoute(path: Routes.cvResult, builder: (_, _) => const CvResultPage()),
      GoRoute(path: Routes.cvReady, builder: (_, _) => const CvReadyPage()),
      GoRoute(
        path: Routes.recommendedJobs,
        builder: (_, _) => const RecommendedJobsPage(),
      ),
      GoRoute(path: Routes.signIn, builder: (_, _) => const SignInPage()),
      GoRoute(path: Routes.signUp, builder: (_, _) => const SignUpPage()),
      GoRoute(
        path: Routes.verifyCode,
        redirect: (_, state) => state.extra is String ? null : Routes.signIn,
        builder: (_, state) => VerifyCodePage(email: state.extra! as String),
      ),
      GoRoute(
        path: Routes.resetPassword,
        redirect: (_, state) =>
            state.extra is ResetToken ? null : Routes.signIn,
        builder: (_, state) =>
            ResetPasswordPage(reset: state.extra! as ResetToken),
      ),
    ],
  );
}

/// Lets go_router re-run its redirect when the session changes.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
