import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  Locale _currentLocale = const Locale('ar');

  bool get isRTL => _currentLocale.languageCode == 'ar';

  TextDirection get textDirection => isRTL ? TextDirection.rtl : TextDirection.ltr;

  ThemeMode get themeMode => _themeMode;

  Locale get locale => _currentLocale;

  void setLocale(Locale newLocale) {
    _currentLocale = newLocale;
    notifyListeners();
  }

  ThemeProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      await _loadPreferences();
      notifyListeners();
    } catch (e) {
      print('Error loading preferences: $e');
      _themeMode = ThemeMode.system;
      _currentLocale = const Locale('ar');
      notifyListeners();
    }
  }

  Locale get currentLocale => _currentLocale;

  Future<void> _loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeMode = prefs.getString('theme_mode');
      final locale = prefs.getString('locale');
      
      if (themeMode != null) {
        _themeMode = themeMode == 'light'
            ? ThemeMode.light
            : themeMode == 'dark'
                ? ThemeMode.dark
                : ThemeMode.system;
      }
      
      if (locale != null) {
        try {
          _currentLocale = Locale(locale);
        } catch (e) {
          print('Invalid locale: $locale');
          _currentLocale = const Locale('ar');
        }
      }
    } catch (e) {
      print('Error loading preferences: $e');
      // Fallback to default values
      _themeMode = ThemeMode.system;
      _currentLocale = const Locale('ar');
    }
  }

  Future<void> toggleTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : _themeMode == ThemeMode.dark
              ? ThemeMode.system
              : ThemeMode.light;

      await prefs.setString('theme_mode', _themeMode.name);
      notifyListeners();
    } catch (e) {
      print('Error toggling theme: $e');
    }
  }

  Future<void> changeLanguage(String languageCode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _currentLocale = Locale(languageCode);
      await prefs.setString('locale', languageCode);
      notifyListeners();
    } catch (e) {
      print('Error changing language: $e');
    }
  }
}
