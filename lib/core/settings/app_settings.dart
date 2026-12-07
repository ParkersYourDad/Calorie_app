import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  bool _userChangedSettings = false;

  @override
  AppSettings build() {
    unawaited(_restore());
    return const AppSettings();
  }

  Future<void> _restore() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      if (_userChangedSettings) return;

      final languageCode = preferences.getString('settings.locale') ?? 'en';
      final isDarkMode = preferences.getBool('settings.dark_mode') ?? false;
      final supportedLanguage = languageCode == 'ar' ? 'ar' : 'en';

      state = AppSettings(
        locale: Locale(supportedLanguage),
        isDarkMode: isDarkMode,
      );
    } catch (_) {
      // Keep safe defaults if local preferences are unavailable.
    }
  }

  void toggleLocale() {
    _userChangedSettings = true;
    final nextCode = state.locale.languageCode == 'en' ? 'ar' : 'en';
    state = state.copyWith(locale: Locale(nextCode));
    unawaited(_persist());
  }

  void toggleTheme() {
    _userChangedSettings = true;
    state = state.copyWith(isDarkMode: !state.isDarkMode);
    unawaited(_persist());
  }

  Future<void> _persist() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        'settings.locale',
        state.locale.languageCode,
      );
      await preferences.setBool('settings.dark_mode', state.isDarkMode);
    } catch (_) {
      // The UI remains usable when persistence is temporarily unavailable.
    }
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsController, AppSettings>(
  AppSettingsController.new,
);
