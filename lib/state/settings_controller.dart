import 'package:flutter/material.dart';

import '../data/services/local_store.dart';

/// App preferences the person can change: language and appearance.
class SettingsController extends ChangeNotifier {
  SettingsController(this._store)
    : _locale = _parseLocale(_store.readLanguage()),
      _themeMode = _parseTheme(_store.readTheme()),
      _address = _store.readAddress();

  static const supported = [Locale('ar'), Locale('en')];

  final LocalStore _store;
  Locale _locale;
  ThemeMode _themeMode;
  String _address;

  Locale get locale => _locale;

  /// Follows the device until the person picks light or dark.
  ThemeMode get themeMode => _themeMode;

  /// The delivery address, remembered between orders.
  String get address => _address;

  Future<void> setAddress(String address) async {
    if (_address == address) return;
    _address = address;
    notifyListeners();
    await _store.writeAddress(address);
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
    await _store.writeLanguage(locale.languageCode);
  }

  /// Switches to the opposite of what is on screen now.
  Future<void> toggleTheme(Brightness current) async {
    _themeMode = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    await _store.writeTheme(_themeMode.name);
  }

  /// Arabic unless English was explicitly chosen.
  static Locale _parseLocale(String? code) =>
      code == 'en' ? const Locale('en') : const Locale('ar');

  static ThemeMode _parseTheme(String? name) => switch (name) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}
