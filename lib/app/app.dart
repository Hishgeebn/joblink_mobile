import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/di/injection.dart';
import '../core/l10n/app_language.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/theme_cubit.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';

class MondayApp extends StatelessWidget {
  const MondayApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<AuthCubit>()),
        BlocProvider.value(value: getIt<ThemeCubit>()),
        BlocProvider.value(value: getIt<LanguageCubit>()),
      ],
      // The colour tokens and the text (tr) are read while building. Screens
      // the router keeps alive (the tabs, the pages under the current one) and
      // const widgets wouldn't build again on their own, so a new theme or
      // language marks every element for a rebuild: the screen on show changes
      // at once. Screens that show jobs and the like key their cubit by the
      // language, so they also load their content again, translated.
      child: BlocListener<LanguageCubit, AppLanguage>(
        listener: (context, _) => _rebuildAll(context as Element),
        child: BlocConsumer<ThemeCubit, ThemeSettings>(
          listener: (context, _) => _rebuildAll(context as Element),
          builder: (context, theme) => BlocBuilder<LanguageCubit, AppLanguage>(
            builder: (context, language) => MaterialApp.router(
              title: 'Monday',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.current,
              routerConfig: router,
              locale: language.locale,
              supportedLocales: [for (final l in AppLanguage.values) l.locale],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
            ),
          ),
        ),
      ),
    );
  }
}

void _rebuildAll(Element element) {
  element.markNeedsBuild();
  element.visitChildren(_rebuildAll);
}
