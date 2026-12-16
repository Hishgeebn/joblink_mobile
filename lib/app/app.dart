import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/di/injection.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/theme_cubit.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';

class JobLinkApp extends StatelessWidget {
  const JobLinkApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<AuthCubit>()),
        BlocProvider.value(value: getIt<ThemeCubit>()),
      ],
      child: BlocConsumer<ThemeCubit, ThemeSettings>(
        // The colour tokens are read while building. Screens the router keeps
        // alive and const widgets wouldn't build again on their own, so a
        // theme change marks every element for a rebuild.
        listener: (context, _) => _rebuildAll(context as Element),
        builder: (context, theme) => MaterialApp.router(
          title: 'JobLink',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.current,
          routerConfig: router,
          locale: const Locale('mn'),
          supportedLocales: const [Locale('mn'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
        ),
      ),
    );
  }
}

void _rebuildAll(Element element) {
  element.markNeedsBuild();
  element.visitChildren(_rebuildAll);
}
