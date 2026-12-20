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
      child: BlocConsumer<ThemeCubit, ThemeSettings>(
        // The colour tokens are read while building. Screens the router keeps
        // alive and const widgets wouldn't build again on their own, so a
        // theme change marks every element for a rebuild.
        listener: (context, _) => _rebuildAll(context as Element),
        // A new language builds every screen from scratch (the key), so each
        // loads its text and its jobs again, translated.
        builder: (context, theme) => BlocBuilder<LanguageCubit, AppLanguage>(
          builder: (context, language) => MaterialApp.router(
            key: ValueKey(language),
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
    );
  }
}

void _rebuildAll(Element element) {
  element.markNeedsBuild();
  element.visitChildren(_rebuildAll);
}
