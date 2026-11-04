import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/widgets/widgets.dart';
import '../../core/currencies.dart';
import '../../core/languages.dart';
import '../../data/speech/speech_service.dart';
import '../../l10n/app_localizations.dart';
import '../capture/widgets/mic_intro_sheet.dart';
import 'settings_controller.dart';

/// Pickers shared by the welcome screen and Settings.

Future<void> pickLanguage(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final current = ref.read(settingsProvider).languageCode;
  // Wrap the choice so "follow the phone" (null) can be told apart from
  // closing the sheet.
  final choice = await showOptionSheet<(String?,)>(
    context,
    title: l10n.language,
    selected: (current,),
    options: [
      SheetOption(value: (null,), label: l10n.phoneLanguage),
      for (final entry in languageNames.entries)
        SheetOption(value: (entry.key,), label: entry.value),
    ],
  );
  if (choice != null) {
    await ref.read(settingsProvider.notifier).setLanguage(choice.$1);
  }
}

Future<void> pickCurrency(BuildContext context, WidgetRef ref) async {
  final choice = await showOptionSheet<String>(
    context,
    title: AppLocalizations.of(context).currency,
    selected: ref.read(currencyCodeProvider),
    options: [
      for (final c in currencies)
        SheetOption(
          value: c.code,
          label: c.code,
          detail: c.name,
          badge: c.symbol,
        ),
    ],
  );
  if (choice != null) {
    await ref.read(settingsProvider.notifier).setCurrency(choice);
  }
}

Future<void> pickThemeMode(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final choice = await showOptionSheet<ThemeMode>(
    context,
    title: l10n.appearance,
    selected: ref.read(settingsProvider).themeMode,
    options: [
      SheetOption(value: ThemeMode.system, label: l10n.themeSystem),
      SheetOption(
        value: ThemeMode.light,
        label: l10n.themeLight,
        detail: l10n.themeLightHint,
      ),
      SheetOption(value: ThemeMode.dark, label: l10n.themeDark),
    ],
  );
  if (choice != null) {
    await ref.read(settingsProvider.notifier).setThemeMode(choice);
  }
}

/// Lists only the languages this phone's recognizer reports, so the owner
/// never picks one that cannot work.
Future<void> pickSpeechLanguage(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final store = ref.read(settingsStoreProvider);
  if (!store.micExplained) {
    if (await showMicIntroSheet(context) != true) return;
    await store.setMicExplained();
  }
  final speech = ref.read(speechServiceProvider);
  final readiness = await speech.initialize();
  if (!context.mounted) return;
  if (readiness != SpeechReadiness.ready) {
    return showMessage(
      context,
      readiness == SpeechReadiness.noPermission
          ? l10n.micPermissionOff
          : l10n.speechUnavailable,
    );
  }
  final locales = await speech.locales();
  if (!context.mounted) return;
  if (locales.isEmpty) return showMessage(context, l10n.speechListUnknown);

  final choice = await showOptionSheet<(String?,)>(
    context,
    title: l10n.speechLanguage,
    selected: (ref.read(settingsProvider).speechLocale,),
    options: [
      SheetOption(
        value: (null,),
        label: l10n.speechAuto,
        detail: l10n.speechAutoHint,
      ),
      for (final locale in locales)
        SheetOption(
          value: (locale.id,),
          label: locale.name,
          detail: locale.tag,
        ),
    ],
  );
  if (choice != null) {
    await ref.read(settingsProvider.notifier).setSpeechLocale(choice.$1);
  }
}

String speechLabel(AppLocalizations l10n, String? id) =>
    id == null ? l10n.speechAuto : id.replaceAll('_', '-');

String languageLabel(AppLocalizations l10n, String? code) =>
    code == null ? l10n.phoneLanguage : languageNames[code] ?? code;

String themeLabel(AppLocalizations l10n, ThemeMode mode) => switch (mode) {
  ThemeMode.system => l10n.themeSystem,
  ThemeMode.light => l10n.themeLight,
  ThemeMode.dark => l10n.themeDark,
};

String currencyLabel(String code) {
  final option = currencyByCode(code);
  return '${option.code} · ${option.symbol}';
}
