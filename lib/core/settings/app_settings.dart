import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppSettings {
  const AppSettings({
    this.locale = const Locale('en'),
    this.isDarkMode = false,
  });

  final Locale locale;
  final bool isDarkMode;

  AppSettings copyWith({Locale? locale, bool? isDarkMode}) {
    return AppSettings(
      locale: locale ?? this.locale,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }
}

class AppSettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => const AppSettings();

  void toggleLocale() {
    final nextCode = state.locale.languageCode == 'en' ? 'ar' : 'en';
    state = state.copyWith(locale: Locale(nextCode));
  }

  void toggleTheme() {
    state = state.copyWith(isDarkMode: !state.isDarkMode);
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsController, AppSettings>(
  AppSettingsController.new,
);
