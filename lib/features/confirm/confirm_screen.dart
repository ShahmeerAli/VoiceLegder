import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

import '../../app/providers.dart';
import '../../app/theme/app_theme.dart';
import '../../app/widgets/widgets.dart';
import '../../domain/entry.dart';
import '../../domain/entry_draft.dart';
import '../../domain/ledger_repository.dart';
import '../../l10n/app_localizations.dart';
import '../settings/settings_controller.dart';
import 'draft_editors.dart';
import 'widgets/draft_card.dart';
import 'widgets/heard_card.dart';
import 'widgets/offline_note.dart';

/// What the capture flow hands to the confirm screen.
class ConfirmArgs {
  const ConfirmArgs({
    this.transcript,
    required this.source,
    required this.locale,
    required this.drafts,
    this.partyNames = const [],
    this.offline = false,
    this.pendingId,
    this.occurredAt,
  });

  /// What the owner said or typed. Null when an entry is started from a
  /// button, for example "Payment received" on a customer's page.
  final String? transcript;
  final EntrySource source;
  final String locale;
  final List<EntryDraft> drafts;
  final List<String> partyNames;

  /// The parser could not be reached; [drafts] are the on-phone guess.
  final bool offline;

  /// Set when checking something said offline; removed once saved.
  final String? pendingId;

  /// When it happened, if not now (for items said earlier offline).
  final DateTime? occurredAt;

  /// "Check later" only makes sense for new, offline utterances.
  bool get canKeepForLater =>
      offline && pendingId == null && transcript != null;
}

/// Shows what the app understood. Nothing is saved until the owner taps Save.
class ConfirmScreen extends ConsumerStatefulWidget {
  const ConfirmScreen({super.key, required this.args});

  final ConfirmArgs args;

  @override
  ConsumerState<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends ConsumerState<ConfirmScreen> {
  // Each draft keeps a stable key so swiping one away never confuses another.
  late final List<(Key, EntryDraft)> _slots = [
    for (final draft in widget.args.drafts) (UniqueKey(), draft),
  ];
  bool _saving = false;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    // A message from the previous screen must not cover the Save button.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
    });
  }

  bool get _canSave =>
      !_saving && _slots.isNotEmpty && _slots.every((s) => s.$2.isReady);

  void _update(Key key, EntryDraft draft) => setState(() {
    final i = _slots.indexWhere((s) => s.$1 == key);
    if (i >= 0) _slots[i] = (key, draft);
  });

  void _discard(Key key) =>
      setState(() => _slots.removeWhere((s) => s.$1 == key));

  void _addBlank() => setState(
    () => _slots.add((UniqueKey(), const EntryDraft(type: EntryType.sale))),
  );

  Future<void> _save() async {
    setState(() => _saving = true);
    final l10n = AppLocalizations.of(context);
    final repository = ref.read(ledgerRepositoryProvider);
    try {
      final ids = await repository.saveDrafts(
        [for (final slot in _slots) slot.$2],
        EntryOrigin(
          source: widget.args.source,
          locale: widget.args.locale,
          currency: ref.read(currencyCodeProvider),
          rawTranscript: widget.args.transcript,
          occurredAt: widget.args.occurredAt ?? DateTime.now(),
        ),
      );
      final pendingId = widget.args.pendingId;
      if (pendingId != null) await repository.deletePending(pendingId);
      if (!mounted) return;
      showUndoSnackBar(
        context,
        message: l10n.savedEntries(ids.length),
        onUndo: () => repository.softDelete(ids),
      );
      _leaving = true;
      context.pop();
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, l10n.saveFailed);
    }
  }

  /// Keeps the utterance to parse when the phone is back online.
  Future<void> _keepForLater() async {
    setState(() => _saving = true);
    final l10n = AppLocalizations.of(context);
    try {
      await ref
          .read(ledgerRepositoryProvider)
          .savePending(
            EntryOrigin(
              source: widget.args.source,
              locale: widget.args.locale,
              currency: ref.read(currencyCodeProvider),
              rawTranscript: widget.args.transcript,
              occurredAt: DateTime.now(),
            ),
          );
      if (!mounted) return;
      showMessage(context, l10n.keptForLater);
      _leaving = true;
      context.pop();
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, l10n.saveFailed);
    }
  }

  Future<void> _confirmLeave() async {
    final l10n = AppLocalizations.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.leaveTitle),
        content: Text(l10n.leaveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.keepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.leaveWithoutSaving),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      _leaving = true;
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currency = ref.watch(currencyCodeProvider);
    final editors = DraftEditors(
      context: context,
      currency: currency,
      partyNames: widget.args.partyNames,
    );

    return PopScope(
      canPop: _leaving || _slots.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.screen,
                  AppSpace.lg,
                  AppSpace.screen,
                  AppSpace.sm,
                ),
                child: AppTopBar(title: l10n.confirmTitle),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.screen,
                    AppSpace.md,
                    AppSpace.screen,
                    AppSpace.xl,
                  ),
                  children: [
                    if (widget.args.offline) ...[
                      OfflineNote(text: l10n.offlineGuess),
                      const SizedBox(height: AppSpace.lg),
                    ],
                    if (widget.args.transcript != null) ...[
                      HeardCard(
                        transcript: widget.args.transcript!,
                        typed: widget.args.source == EntrySource.typed,
                      ),
                      const SizedBox(height: AppSpace.lg),
                    ],
                    if (_slots.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpace.lg,
                        ),
                        child: Text(
                          l10n.nothingUnderstood,
                          textAlign: TextAlign.center,
                          style: context.text.bodyLarge,
                        ),
                      ),
                    for (final (key, draft) in _slots)
                      Padding(
                        key: key,
                        padding: const EdgeInsets.only(bottom: AppSpace.lg),
                        child: Dismissible(
                          key: key,
                          onDismissed: (_) => _discard(key),
                          child: DraftCard(
                            draft: draft,
                            currency: currency,
                            editors: editors,
                            onChanged: (d) => _update(key, d),
                            onDiscard: () => _discard(key),
                          ),
                        ),
                      ),
                    Align(
                      child: PillButton(
                        label: l10n.addEntry,
                        icon: RemixIcons.add_line,
                        variant: PillVariant.quiet,
                        compact: true,
                        onPressed: _addBlank,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.screen,
                  AppSpace.sm,
                  AppSpace.screen,
                  AppSpace.md,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_slots.isNotEmpty && !_canSave && !_saving)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.sm),
                        child: Text(
                          l10n.fixToSave,
                          textAlign: TextAlign.center,
                          style: context.text.bodySmall,
                        ),
                      ),
                    PillButton(
                      label: l10n.saveEntries(_slots.length),
                      icon: RemixIcons.check_line,
                      onPressed: _canSave ? _save : null,
                      expand: true,
                    ),
                    if (widget.args.canKeepForLater) ...[
                      const SizedBox(height: AppSpace.sm),
                      PillButton(
                        label: l10n.checkLater,
                        icon: RemixIcons.time_line,
                        variant: PillVariant.quiet,
                        onPressed: _saving ? null : _keepForLater,
                        expand: true,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
