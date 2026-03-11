import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  bool _isInitialized = false;
  bool _hasError = false;
  static const String _prefsKey = 'themeMode';

  ThemeMode get themeMode => _themeMode;
  bool get isInitialized => _isInitialized;
  bool get hasError => _hasError;

  Future<void> initialize() async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      final prefs = await SharedPreferences.getInstance();
      final savedMode = prefs.getString(_prefsKey);

      _themeMode = switch (savedMode) {
        'dark' => ThemeMode.dark,
        'light' => ThemeMode.light,
        _ => ThemeMode.system,
      };

      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('ThemeProvider initialization error: $e');
      _themeMode = ThemeMode.system;
      _hasError = true;
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> setTheme(ThemeMode mode) async {
    if (!_isInitialized || _themeMode == mode) return;

    _themeMode = mode;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, mode.toString().split('.').last);
      _hasError = false;
    } catch (e) {
      debugPrint('ThemeProvider save error: $e');
      _hasError = true;
      notifyListeners();
    }
  }

  Future<void> toggleTheme([bool? isDark]) async {
    final newMode =
        isDark != null
            ? (isDark ? ThemeMode.dark : ThemeMode.light)
            : (_themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);

    await setTheme(newMode);
  }
}
