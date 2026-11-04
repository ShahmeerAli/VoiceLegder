import 'entry.dart';
import 'entry_draft.dart';
import 'parsing.dart';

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

/// Something the owner said while offline, waiting to be parsed or checked.
class PendingParse {
  const PendingParse({
    required this.id,
    required this.origin,
    required this.createdAt,
    this.result,
    this.attempts = 0,
  });

  final String id;

  /// Always has a transcript.
  final EntryOrigin origin;
  final DateTime createdAt;

  /// Null until the parser has read it.
  final ParseResult? result;
  final int attempts;

  String get transcript => origin.rawTranscript!;

  /// Parsed and waiting for the owner to check it.
  bool get isReady => result != null;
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

  /// Keeps an utterance to parse when the phone is online. Returns its id.
  Future<String> savePending(EntryOrigin origin);

  /// Oldest first.
  Stream<List<PendingParse>> watchPending();

  Future<List<PendingParse>> pending();

  Future<void> markParsed(String id, ParseResult result);

  /// Counts a failed parse attempt.
  Future<void> markAttempt(String id);

  Future<void> deletePending(String id);

  /// Puts a deleted item back, for Undo.
  Future<void> restorePending(PendingParse item);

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
