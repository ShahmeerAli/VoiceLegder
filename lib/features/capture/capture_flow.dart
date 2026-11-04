import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/widgets/widgets.dart';
import '../../core/money.dart';
import '../../domain/entry.dart';
import '../../domain/entry_draft.dart';
import '../../domain/ledger_repository.dart';
import '../../domain/parsing.dart';
import '../../l10n/app_localizations.dart';
import '../confirm/confirm_screen.dart';
import '../settings/settings_controller.dart';
import 'widgets/listening_sheet.dart';
import 'widgets/mic_intro_sheet.dart';

/// Drafts for the confirm card from a parser result.
List<EntryDraft> draftsFrom(ParseResult result, String currency) => [
  for (final parsed in result.entries)
    EntryDraft.fromParsed(parsed, (v) => Money.toMinor(v, currency)),
];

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

  /// Opens something said offline. Parsed items show the parser's result;
  /// items still waiting show the on-phone guess.
  Future<void> openPending(PendingParse item) async {
    final names = await _partyNames();
    final currency = item.origin.currency;
    List<EntryDraft> drafts;
    if (item.isReady) {
      drafts = draftsFrom(item.result!, currency);
    } else {
      drafts = await _localDrafts(
        _request(item.transcript, item.origin.locale, currency, names),
      );
    }
    if (!context.mounted) return;
    await context.push(
      AppRoutes.confirm,
      extra: ConfirmArgs(
        transcript: item.transcript,
        source: item.origin.source,
        locale: item.origin.locale,
        drafts: drafts,
        partyNames: names,
        offline: !item.isReady,
        pendingId: item.id,
        occurredAt: item.origin.occurredAt,
      ),
    );
  }

  String get _appLocale => Localizations.localeOf(context).toLanguageTag();

  Future<List<String>> _partyNames() async => [
    for (final p in await ref.read(ledgerRepositoryProvider).parties()) p.name,
  ];

  ParseRequest _request(
    String transcript,
    String locale,
    String currency,
    List<String> names,
  ) => ParseRequest(
    transcript: transcript,
    locale: locale,
    currency: currency,
    knownParties: names,
  );

  Future<List<EntryDraft>> _localDrafts(ParseRequest request) async {
    try {
      final result = await ref.read(localParserProvider).parse(request);
      return draftsFrom(result, request.currency);
    } on Exception {
      return const [];
    }
  }

  Future<void> _confirm(
    String transcript,
    EntrySource source,
    String locale,
  ) async {
    final currency = ref.read(currencyCodeProvider);
    final names = await _partyNames();
    final request = _request(transcript, locale, currency, names);

    List<EntryDraft> drafts;
    var offline = false;
    try {
      final result = await ref.read(entryParserProvider).parse(request);
      drafts = draftsFrom(result, currency);
    } on ParserUnavailable {
      // Offline: show the on-phone guess; the owner can keep it for later.
      offline = true;
      drafts = await _localDrafts(request);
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
        offline: offline,
      ),
    );
  }
}
