import 'package:flutter/material.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

/// Reads and writes the owner's settings on the device.
class SettingsStore {
  SettingsStore(this._prefs);

  final SharedPreferences _prefs;

  static const _language = 'language_code';
  static const _currency = 'currency_code';
  static const _theme = 'theme_mode';
  static const _onboarded = 'onboarded';

  /// Null means "follow the phone's language".
  String? get languageCode => _prefs.getString(_language);

  Future<void> setLanguageCode(String? code) => code == null
      ? _prefs.remove(_language)
      : _prefs.setString(_language, code);

  String? get currencyCode => _prefs.getString(_currency);

  Future<void> setCurrencyCode(String code) =>
      _prefs.setString(_currency, code);

  ThemeMode get themeMode =>
      ThemeMode.values.asNameMap()[_prefs.getString(_theme)] ??
      ThemeMode.system;

  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString(_theme, mode.name);

  bool get onboarded => _prefs.getBool(_onboarded) ?? false;

  Future<void> setOnboarded() => _prefs.setBool(_onboarded, true);
}
