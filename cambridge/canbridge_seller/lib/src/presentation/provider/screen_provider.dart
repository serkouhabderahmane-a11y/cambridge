import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:shared_preferences/shared_preferences.dart";

class ScreenNotifier extends Notifier<bool> {
  @override
  build() {
    return false;
  }

  updateLoading({required bool isLoading}) {
    state = isLoading;
  }
}

final screenNotifierProvider = NotifierProvider<ScreenNotifier, bool>(() {
  return ScreenNotifier();
});

class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ThemeMode.light;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('use_system_theme', mode == ThemeMode.system);
    await prefs.setBool('dark_mode', mode == ThemeMode.dark);
    state = mode;
  }

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final useSystem = prefs.getBool('use_system_theme') ?? false;
    final isDark = prefs.getBool('dark_mode') ?? false;
    
    if (useSystem) {
      state = ThemeMode.system;
    } else {
      state = isDark ? ThemeMode.dark : ThemeMode.light;
    }
  }
}

final themeNotifierProvider = NotifierProvider<ThemeNotifier, ThemeMode>(() {
  return ThemeNotifier();
});

class LanguageNotifier extends Notifier<String> {
  @override
  String build() {
    return 'en';
  }

  Future<void> setLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', languageCode);
    state = languageCode;
  }

  Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLanguage = prefs.getString('app_language') ?? 'en';
    state = savedLanguage;
  }

  String getCurrentLanguageName() {
    switch (state) {
      case 'fr':
        return 'French';
      case 'ar':
        return 'Arabic';
      default:
        return 'English';
    }
  }
}

final languageNotifierProvider = NotifierProvider<LanguageNotifier, String>(() {
  return LanguageNotifier();
});
