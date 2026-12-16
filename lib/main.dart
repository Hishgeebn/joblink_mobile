import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/router.dart';
import 'core/di/injection.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  final auth = getIt<AuthCubit>()..loadUser();
  runApp(
    JobLinkApp(
      router: createRouter(onboarding: getIt(), auth: auth),
    ),
  );
}
