import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

// Keys for SharedPreferences
class PrefKeys {
  static const String themeMode = 'theme_mode';
  static const String languageCode = 'language_code';
}

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate> localizationsDelegates = [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('es'),
  ];

  late Map<String, String> _localizedStrings;

  // Simple map for demo purposes. In a real app, load from ARB/JSON files.
  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'appTitle': 'MovieExplorer',
      'popularMovies': 'Popular Movies',
      'favorites': 'Favorites',
      'settings': 'Settings',
      'darkMode': 'Dark Mode',
      'language': 'Language',
      'searchHint': 'Search movies...',
      'noMovies': 'No movies found',
      'overview': 'Overview',
      'releaseDate': 'Release Date',
      'noFavorites': 'No favorites yet',
      'error': 'Error loading data',
      'retry': 'Retry',
      'storyline': 'Storyline',
    },
    'es': {
      'appTitle': 'Explorador de Películas',
      'popularMovies': 'Películas Populares',
      'favorites': 'Favoritos',
      'settings': 'Configuración',
      'darkMode': 'Modo Oscuro',
      'language': 'Idioma',
      'searchHint': 'Buscar películas...',
      'noMovies': 'No se encontraron películas',
      'overview': 'Sinopsis',
      'releaseDate': 'Fecha de lanzamiento',
      'noFavorites': 'Aún no hay favoritos',
      'error': 'Error cargando datos',
      'retry': 'Reintentar',
      'storyline': 'Resumen',
    },
  };

  Future<bool> load() async {
    _localizedStrings = _localizedValues[locale.languageCode] ?? _localizedValues['en']!;
    return true;
  }

  String translate(String key) {
    return _localizedStrings[key] ?? key;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'es'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    AppLocalizations localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension AppLocalizationsExtension on BuildContext {
  String tr(String key) => AppLocalizations.of(this)?.translate(key) ?? key;
}