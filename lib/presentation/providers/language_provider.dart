import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  static const _storageKey = 'app_locale';

  Locale _locale = const Locale('en');
  Locale get locale => _locale;

  LanguageProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_storageKey);

    if (saved == null) return;

    final parts = saved.split('_');
    _locale = parts.length == 2 ? Locale(parts[0], parts[1]) : Locale(parts[0]);

    notifyListeners();
  }

  Future<void> change(Locale locale) async {
    _locale = locale;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final value = locale.countryCode == null
        ? locale.languageCode
        : '${locale.languageCode}_${locale.countryCode}';

    await prefs.setString(_storageKey, value);
  }
}
