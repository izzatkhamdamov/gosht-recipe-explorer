import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the user's settings (currently only dark mode)
/// using shared_preferences, so they survive an app restart.
class SettingsStorage {
  static const String _darkModeKey = 'dark_mode';

  /// Returns true if the user turned dark mode on last time.
  Future<bool> loadDarkMode() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false; // Light mode by default.
  }

  /// Saves the dark mode choice.
  Future<void> saveDarkMode(bool isDarkMode) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, isDarkMode);
  }
}
