import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../app/providers.dart';
import '../../core/currencies.dart';
import '../../data/prefs/settings_store.dart';

@immutable
class AppSettings {
  const AppSettings({
    required this.languageCode,
    required this.currencyCode,
    required this.themeMode,
    required this.onboarded,
    this.speechLocale,
  });

  /// Null means "follow the phone's language".
  final String? languageCode;
  final String currencyCode;
  final ThemeMode themeMode;
  final bool onboarded;

  /// Recognizer locale id chosen by the owner. Null means automatic.
  final String? speechLocale;

  Locale? get locale => languageCode == null ? null : Locale(languageCode!);

  AppSettings copyWith({
    ValueGetter<String?>? languageCode,
    String? currencyCode,
    ThemeMode? themeMode,
    bool? onboarded,
    ValueGetter<String?>? speechLocale,
  }) {
    return AppSettings(
      languageCode: languageCode != null ? languageCode() : this.languageCode,
      currencyCode: currencyCode ?? this.currencyCode,
      themeMode: themeMode ?? this.themeMode,
      onboarded: onboarded ?? this.onboarded,
      speechLocale: speechLocale != null ? speechLocale() : this.speechLocale,
    );
  }
}

class SettingsController extends Notifier<AppSettings> {
  SettingsStore get _store => ref.read(settingsStoreProvider);

  @override
  AppSettings build() {
    final store = ref.watch(settingsStoreProvider);
    final region =
        WidgetsBinding.instance.platformDispatcher.locale.countryCode;
    return AppSettings(
      languageCode: store.languageCode,
      currencyCode: store.currencyCode ?? currencyForRegion(region),
      themeMode: store.themeMode,
      onboarded: store.onboarded,
      speechLocale: store.speechLocale,
    );
  }

  Future<void> setLanguage(String? code) async {
    state = state.copyWith(languageCode: () => code);
    await _store.setLanguageCode(code);
  }

  Future<void> setCurrency(String code) async {
    state = state.copyWith(currencyCode: code);
    await _store.setCurrencyCode(code);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _store.setThemeMode(mode);
  }

  Future<void> setSpeechLocale(String? id) async {
    state = state.copyWith(speechLocale: () => id);
    await _store.setSpeechLocale(id);
  }

  /// Saves the guessed currency too, so it no longer depends on the phone.
  Future<void> completeOnboarding() async {
    await _store.setCurrencyCode(state.currencyCode);
    await _store.setOnboarded();
    state = state.copyWith(onboarded: true);
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

/// ISO 4217 code of the shop's currency.
final currencyCodeProvider = Provider<String>(
  (ref) => ref.watch(settingsProvider.select((s) => s.currencyCode)),
);

final packageInfoProvider = FutureProvider<PackageInfo>(
  (ref) => PackageInfo.fromPlatform(),
);
