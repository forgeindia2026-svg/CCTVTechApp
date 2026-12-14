import 'package:flutter/material.dart';
import '../services/flutter_secure_storage_service.dart';

class ThemeManager {
  static const String _storageKey = 'sk_app_theme_mode';
  static final ValueNotifier<ThemeMode> themeModeNotifier = ValueNotifier<ThemeMode>(ThemeMode.dark);

  static bool get isDarkMode => themeModeNotifier.value == ThemeMode.dark;
  static ThemeMode get currentThemeMode => themeModeNotifier.value;

  static Future<void> initialize() async {
    try {
      final storage = FlutterSecureStorageServiceImpl();
      final saved = await storage.read(key: _storageKey);
      if (saved == 'light') {
        themeModeNotifier.value = ThemeMode.light;
      } else if (saved == 'system') {
        themeModeNotifier.value = ThemeMode.system;
      } else {
        themeModeNotifier.value = ThemeMode.dark;
      }
    } catch (_) {
      themeModeNotifier.value = ThemeMode.dark;
    }
  }

  static Future<void> setThemeMode(ThemeMode mode) async {
    themeModeNotifier.value = mode;
    try {
      final storage = FlutterSecureStorageServiceImpl();
      final String val = mode == ThemeMode.light ? 'light' : mode == ThemeMode.system ? 'system' : 'dark';
      await storage.write(key: _storageKey, value: val);
    } catch (_) {}
  }

  static Future<void> toggleTheme() async {
    final next = isDarkMode ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }
}
