import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode { system, light, dark }

class SettingsProvider extends ChangeNotifier {
  AppThemeMode _themeMode = AppThemeMode.system;
  double _fontSize = 16.0;
  double _lineHeight = 1.6;
  bool _repeatSections = false;

  AppThemeMode get themeMode => _themeMode;
  double get fontSize => _fontSize;
  double get lineHeight => _lineHeight;
  bool get repeatSections => _repeatSections;

  ThemeMode get effectiveThemeMode {
    switch (_themeMode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final theme = prefs.getString('themeMode') ?? 'system';
    _themeMode = AppThemeMode.values.firstWhere(
      (mode) => mode.name == theme,
      orElse: () => AppThemeMode.system,
    );
    _fontSize = prefs.getDouble('fontSize') ?? 16.0;
    _lineHeight = prefs.getDouble('lineHeight') ?? 1.6;
    _repeatSections = prefs.getBool('repeatSections') ?? false;
    notifyListeners();
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeMode', mode.name);
  }

  Future<void> setFontSize(double size) async {
    _fontSize = size;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('fontSize', size);
  }

  Future<void> setLineHeight(double height) async {
    _lineHeight = height;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('lineHeight', height);
  }

  Future<void> setRepeatSections(bool value) async {
    _repeatSections = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('repeatSections', value);
  }
}
