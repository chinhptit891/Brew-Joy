import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists the user's chosen locale and exposes it to the app.
class LocaleProvider extends ChangeNotifier {
  LocaleProvider._(this._locale);

  static const String _key = 'app_locale';

  Locale _locale;

  Locale get locale => _locale;

  static Future<LocaleProvider> init() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key);
    final locale = code == 'en' ? const Locale('en') : const Locale('vi');
    return LocaleProvider._(locale);
  }

  /// True when the user has explicitly chosen a language before.
  static Future<bool> hasChoice() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_key);
  }

  Future<void> setLocale(Locale locale) async {
    if (locale == _locale) return;
    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, locale.languageCode);
    notifyListeners();
  }
}
