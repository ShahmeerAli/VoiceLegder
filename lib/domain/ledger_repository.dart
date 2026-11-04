import 'entry.dart';
import 'entry_draft.dart';

/// Facts about where an entry came from, shared by all drafts of one
/// utterance.
class EntryOrigin {
  const EntryOrigin({
    required this.source,
    required this.locale,
    required this.currency,
    this.rawTranscript,
    required this.occurredAt,
  });

  final EntrySource source;
  final String locale;
  final String currency;
  final String? rawTranscript;
  final DateTime occurredAt;
}

/// Storage for entries and parties. The drift implementation lives in
/// `data/db`.
abstract interface class LedgerRepository {
  /// Newest first. Confirmed, not deleted. [type] filters by kind.
  Stream<List<LedgerEntry>> watchEntries({int? limit, EntryType? type});

  /// Every confirmed, not-deleted entry, newest first. Read once, for export.
  Future<List<LedgerEntry>> allEntries();

  /// Confirmed entries with `from <= occurredAt < to`.
  Stream<List<LedgerEntry>> watchBetween(DateTime from, DateTime to);

  /// Every confirmed entry linked to a customer, for balances.
  Stream<List<LedgerEntry>> watchPartyEntries();

  Future<List<Party>> parties();

  /// All parties, sorted by name.
  Stream<List<Party>> watchParties();

  /// Renames a party and sets or clears its phone number. Throws
  /// [DuplicatePartyName] if another party already has [name].
  Future<void> updateParty(String id, {required String name, String? phone});

  /// Saves the drafts as confirmed entries and returns their ids.
  /// Customers are matched by name (ignoring case) or created.
  Future<List<String>> saveDrafts(List<EntryDraft> drafts, EntryOrigin origin);

  /// Soft delete, so it can be undone.
  Future<void> softDelete(List<String> ids);

  Future<void> restore(List<String> ids);
}

/// Another customer already uses this name (ignoring case).
class DuplicatePartyName implements Exception {
  const DuplicatePartyName(this.name);

  final String name;

  @override
  String toString() => 'DuplicatePartyName($name)';
}
