import 'package:go_router/go_router.dart';

import '../features/home/presentation/pages/home_page.dart';
import '../features/onboarding/data/onboarding_repository.dart';
import '../features/onboarding/presentation/pages/onboarding_page.dart';
import 'routes.dart';

GoRouter createRouter(OnboardingRepository onboarding) => GoRouter(
  initialLocation: onboarding.isCompleted ? Routes.home : Routes.onboarding,
  routes: [
    GoRoute(path: Routes.home, builder: (_, _) => const HomePage()),
    GoRoute(path: Routes.onboarding, builder: (_, _) => const OnboardingPage()),
  ],
);
