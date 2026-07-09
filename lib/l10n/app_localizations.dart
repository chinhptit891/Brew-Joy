import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

/// Lightweight i18n without external packages.
///
/// Translations live in `assets/i18n/app_<locale>.json`. Use [t] for plain
/// strings and [tp] when the value contains `{placeholder}` substitutions.
class AppLocalizations {
  AppLocalizations._(this._strings);

  final Map<String, String> _strings;

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const supportedLocales = [
    Locale('vi'),
    Locale('en'),
  ];

  static AppLocalizations of(BuildContext context) {
    final l = Localizations.of<AppLocalizations>(context, AppLocalizations);
    // Fallback so the app never crashes before the delegate loads.
    return l ?? AppLocalizations._(const {});
  }

  /// Returns the raw translated string for [key].
  String t(String key) => _strings[key] ?? key;

  /// Returns the translated string with `{name}` placeholders replaced.
  String tp(String key, Map<String, String> params) {
    var s = t(key);
    for (final e in params.entries) {
      s = s.replaceAll('{${e.key}}', e.value);
    }
    return s;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales.any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final code = locale.languageCode;
    final json =
        await rootBundle.loadString('assets/i18n/app_$code.json');
    final map = jsonDecode(json) as Map<String, dynamic>;
    return AppLocalizations._(map.map((k, v) => MapEntry(k, v.toString())));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
