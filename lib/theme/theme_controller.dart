import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists and broadcasts the user's selected [ThemeMode] across the app.
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController({ThemeMode initialMode = ThemeMode.system})
      : super(initialMode);

  static const String storageKey = 'theme_mode';

  static final ThemeController instance = ThemeController();

  static ThemeMode parseMode(String? raw) {
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  static String serializeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  /// Loads the saved preference from [SharedPreferences].
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      value = parseMode(prefs.getString(storageKey));
    } catch (e) {
      debugPrint('Failed to load theme preference: $e');
    }
  }

  /// Updates the active theme immediately and persists it.
  Future<void> setThemeMode(ThemeMode mode) async {
    if (value == mode) return;
    value = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, serializeMode(mode));
    } catch (e) {
      debugPrint('Failed to save theme preference: $e');
    }
  }
}
