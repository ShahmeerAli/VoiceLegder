import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/widgets/undo_snackbar.dart';
import '../../domain/entry.dart';
import '../../l10n/app_localizations.dart';
import 'ledger_providers.dart';

/// Soft-deletes [entry] and offers Undo for 10 seconds.
void deleteEntry(BuildContext context, WidgetRef ref, LedgerEntry entry) {
  final repository = ref.read(ledgerRepositoryProvider);
  final hidden = ref.read(hiddenEntriesProvider.notifier);
  hidden.hide(entry.id);
  repository.softDelete([entry.id]);
  showUndoSnackBar(
    context,
    message: AppLocalizations.of(context).entryDeleted,
    onUndo: () async {
      await repository.restore([entry.id]);
      hidden.show(entry.id);
    },
  );
}

/// [entries] without the ones being deleted right now.
List<LedgerEntry> visibleEntries(WidgetRef ref, List<LedgerEntry> entries) {
  final hidden = ref.watch(hiddenEntriesProvider);
  if (hidden.isEmpty) return entries;
  return [
    for (final e in entries)
      if (!hidden.contains(e.id)) e,
  ];
}
