import 'package:shared_preferences/shared_preferences.dart';

/// Локальні налаштування через SharedPreferences (завдання 1).
class SettingsService {
  static const _keyTheme = 'settings_theme_dark';
  static const _keyLanguage = 'settings_language';
  static const _keyLastLogin = 'settings_last_login';

  /// Темна тема увімкнена / вимкнена.
  Future<void> saveTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyTheme, isDark);
  }

  /// За замовчуванням [false] (світла тема).
  Future<bool> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyTheme) ?? false;
  }

  /// Мова інтерфейсу: 'uk' або 'en'.
  Future<void> saveLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, lang);
  }

  /// За замовчуванням 'uk'.
  Future<String> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLanguage) ?? 'uk';
  }

  /// Дата останнього входу в ISO 8601.
  Future<void> saveLastLogin(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastLogin, date.toIso8601String());
  }

  /// [null], якщо входу ще не було.
  Future<DateTime?> loadLastLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyLastLogin);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  /// Скидає всі налаштування, які зберігає цей сервіс.
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyTheme);
    await prefs.remove(_keyLanguage);
    await prefs.remove(_keyLastLogin);
  }
}
