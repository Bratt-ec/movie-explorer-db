import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:equatable/equatable.dart';
import '../../../core/l10n/app_localizations.dart';

// Events
abstract class SettingsEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class ToggleThemeEvent extends SettingsEvent {}

class ChangeLanguageEvent extends SettingsEvent {
  final String languageCode;
  ChangeLanguageEvent(this.languageCode);
}

// State
class SettingsState extends Equatable {
  final ThemeMode themeMode;
  final Locale locale;

  const SettingsState({required this.themeMode, required this.locale});

  factory SettingsState.initial() {
    return const SettingsState(themeMode: ThemeMode.system, locale: Locale('en'));
  }

  SettingsState copyWith({ThemeMode? themeMode, Locale? locale}) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
    );
  }

  @override
  List<Object> get props => [themeMode, locale];
}

// BLoC
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SharedPreferences prefs;

  SettingsBloc({required this.prefs}) : super(SettingsState.initial()) {
    on<SettingsEvent>((event, emit) {
    });

    _loadSettings();

    on<ToggleThemeEvent>((event, emit) async {
      final newMode = state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
      await prefs.setString(PrefKeys.themeMode, newMode.toString());
      emit(state.copyWith(themeMode: newMode));
    });

    on<ChangeLanguageEvent>((event, emit) async {
      final newLocale = Locale(event.languageCode);
      await prefs.setString(PrefKeys.languageCode, event.languageCode);
      emit(state.copyWith(locale: newLocale));
    });
  }

  void _loadSettings() {
    final themeString = prefs.getString(PrefKeys.themeMode);
    final langString = prefs.getString(PrefKeys.languageCode);

    ThemeMode mode = ThemeMode.system;
    if (themeString == ThemeMode.dark.toString()) mode = ThemeMode.dark;
    if (themeString == ThemeMode.light.toString()) mode = ThemeMode.light;

    final locale = langString != null ? Locale(langString) : const Locale('en');

    add(_LoadSettingsInternal(mode, locale));
  }
}

class _LoadSettingsInternal extends SettingsEvent {
  final ThemeMode mode;
  final Locale locale;
  _LoadSettingsInternal(this.mode, this.locale);
}

class SettingsBlocImpl extends SettingsBloc {
  SettingsBlocImpl({required super.prefs}) {
    on<_LoadSettingsInternal>((event, emit) {
      emit(state.copyWith(themeMode: event.mode, locale: event.locale));
    });
  }
}