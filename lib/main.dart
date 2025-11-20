import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:get_it/get_it.dart';
import 'package:moviedb_app/core/constants/app_routes.dart';

import 'core/di/injection_container.dart' as di;
import 'core/theme/app_theme.dart';
import 'core/l10n/app_localizations.dart';

import 'presentation/bloc/movies/movies_bloc.dart';
import 'presentation/bloc/favorites/favorites_bloc.dart';
import 'presentation/bloc/settings/settings_bloc.dart';

import 'presentation/pages/home_page.dart';
import 'presentation/pages/detail_page.dart';
import 'presentation/pages/favorites_page.dart';
import 'presentation/pages/settings_page.dart';
import 'domain/entities/movie.dart';

final sl = GetIt.instance;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();

  // Register SettingsBloc explicitly here or in DI
  // sl.registerFactory(() => SettingsBlocImpl(prefs: sl()));

  runApp(const MyApp());
}

// Custom Transition for GoRouter
CustomTransitionPage buildPageWithDefaultTransition<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}

final _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomePage(),
      routes: [
        GoRoute(
          path: AppRoutes.settings,
          builder: (context, state) => const SettingsPage(),
        ),
        GoRoute(
          path: AppRoutes.favorites,
          builder: (context, state) => const FavoritesPage(),
        ),
        GoRoute(
          path: AppRoutes.detail,
          pageBuilder: (context, state) {
            final movie = state.extra as Movie;
            return buildPageWithDefaultTransition(
              context: context,
              state: state,
              child: DetailPage(movie: movie)
            );
          },
        ),
      ],
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<MoviesBloc>()),
        BlocProvider(create: (_) => sl<FavoritesBloc>()..add(LoadFavorites())),
        BlocProvider(create: (_) => sl<SettingsBloc>()), // Use the Impl that loads prefs
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          return MaterialApp.router(
            title: 'MovieExplorer',
            debugShowCheckedModeBanner: false,

            // Theme Config
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: state.themeMode,

            // Localization Config
            locale: state.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,

            routerConfig: _router,
          );
        },
      ),
    );
  }
}