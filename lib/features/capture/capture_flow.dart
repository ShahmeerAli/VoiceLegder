import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/widgets/widgets.dart';
import '../../core/money.dart';
import '../../domain/entry.dart';
import '../../domain/entry_draft.dart';
import '../../domain/parsing.dart';
import '../../l10n/app_localizations.dart';
import '../confirm/confirm_screen.dart';
import '../settings/settings_controller.dart';
import 'widgets/listening_sheet.dart';
import 'widgets/mic_intro_sheet.dart';

/// From the mic or keyboard to the confirm screen.
class CaptureFlow {
  CaptureFlow(this.context, this.ref);

  final BuildContext context;
  final WidgetRef ref;

  Future<void> speak() async {
    final store = ref.read(settingsStoreProvider);
    if (!store.micExplained) {
      final proceed = await showMicIntroSheet(context);
      if (proceed == null || !context.mounted) return;
      if (!proceed) return type();
      await store.setMicExplained();
      if (!context.mounted) return;
    }
    final outcome = await showListeningSheet(context);
    if (outcome == null || !context.mounted) return;
    if (outcome.typeInstead) return type();
    await _confirm(
      outcome.transcript!,
      EntrySource.voice,
      outcome.localeTag ?? _appLocale,
    );
  }

  Future<void> type() async {
    final l10n = AppLocalizations.of(context);
    final text = await showTextInputSheet(
      context,
      title: l10n.typeTitle,
      hint: l10n.exampleHint,
      maxLength: 300,
    );
    if (text == null || text.isEmpty || !context.mounted) return;
    await _confirm(text, EntrySource.typed, _appLocale);
  }

  String get _appLocale => Localizations.localeOf(context).toLanguageTag();

  Future<void> _confirm(
    String transcript,
    EntrySource source,
    String locale,
  ) async {
    final currency = ref.read(currencyCodeProvider);
    final parties = await ref.read(ledgerRepositoryProvider).parties();
    final names = [for (final p in parties) p.name];

    List<EntryDraft> drafts;
    try {
      final result = await ref
          .read(entryParserProvider)
          .parse(
            ParseRequest(
              transcript: transcript,
              locale: locale,
              currency: currency,
              knownParties: names,
            ),
          );
      drafts = [
        for (final parsed in result.entries)
          EntryDraft.fromParsed(parsed, (v) => Money.toMinor(v, currency)),
      ];
    } on Exception {
      // The owner can still fill the entry in by hand.
      drafts = const [];
    }
    if (!context.mounted) return;
    await context.push(
      AppRoutes.confirm,
      extra: ConfirmArgs(
        transcript: transcript,
        source: source,
        locale: locale,
        drafts: drafts,
        partyNames: names,
      ),
    );
  }
}
