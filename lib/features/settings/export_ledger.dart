import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/widgets/undo_snackbar.dart';
import '../../data/export/csv_export.dart';
import '../../l10n/app_localizations.dart';

/// Saves every confirmed entry as a CSV file and opens the share sheet, so
/// the owner can keep it in Drive, email it or send it on WhatsApp.
Future<void> exportLedger(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  try {
    final entries = await ref.read(ledgerRepositoryProvider).allEntries();
    if (entries.isEmpty) {
      if (context.mounted) showMessage(context, l10n.nothingToExport);
      return;
    }
    final dir = await ref.read(exportDirectoryProvider)();
    final file = await writeLedgerCsv(entries, dir);
    await ref
        .read(outboundProvider)
        .shareFile(
          file.path,
          mimeType: 'text/csv',
          name: file.uri.pathSegments.last,
        );
  } on Exception {
    if (context.mounted) showMessage(context, l10n.exportFailed);
  }
}
