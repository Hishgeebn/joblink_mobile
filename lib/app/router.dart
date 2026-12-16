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
import '../features/cv/presentation/pages/recommended_jobs_page.dart';
import '../features/home/presentation/pages/home_page.dart';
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
      GoRoute(path: Routes.home, builder: (_, _) => const HomePage()),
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
