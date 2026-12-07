import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef Settings = ({ThemeMode theme, String language});

final storedSettingsProvider = Provider<Settings>(
  (ref) => (theme: ThemeMode.system, language: 'en'),
);

final preferencesProvider = NotifierProvider<Preferences, Settings>(
  Preferences.new,
);

class Preferences extends Notifier<Settings> {
  static const appearance = 'appearance';
  static const language = 'language';
  final _storage = SharedPreferencesAsync();

  @override
  Settings build() => ref.watch(storedSettingsProvider);

  static Future<Settings> load() async {
    final storage = SharedPreferencesAsync();
    try {
      final themeName = await storage.getString(appearance);
      final code = await storage.getString(language);
      return (
        theme:
            ThemeMode.values
                .where((mode) => mode.name == themeName)
                .firstOrNull ??
            ThemeMode.system,
        language: code == 'tr' ? 'tr' : 'en',
      );
    } on Exception {
      return (theme: ThemeMode.system, language: 'en');
    }
  }

  Future<bool> setTheme(ThemeMode theme) => _save(
    appearance,
    theme.name,
    () => (theme: theme, language: state.language),
  );

  Future<bool> setLanguage(String code) =>
      _save(language, code, () => (theme: state.theme, language: code));

  Future<bool> _save(String key, String value, Settings Function() next) async {
    try {
      await _storage.setString(key, value);
      if (ref.mounted) state = next();
      return true;
    } on Exception {
      return false;
    }
  }
}
