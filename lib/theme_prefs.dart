import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ThemePrefs {
  ThemePrefs._();

  // The Android implementation encrypts values with keys protected by Keystore.
  static const _storage = FlutterSecureStorage();
  static const _key = 'app_theme_mode';

  static Future<ThemeMode> loadThemeMode() async {
    final value = await _storage.read(key: _key);
    return value == 'light' ? ThemeMode.light : ThemeMode.dark;
  }

  static Future<void> saveThemeMode(bool isDarkMode) {
    return _storage.write(key: _key, value: isDarkMode ? 'dark' : 'light');
  }
}
