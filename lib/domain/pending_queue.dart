import 'ledger_repository.dart';
import 'parsing.dart';

/// Parses what the owner said while offline, once the parser is reachable.
/// Results wait for the owner's tap; nothing is confirmed here.
class PendingQueue {
  PendingQueue(this._repository, this._parser);

  final LedgerRepository _repository;
  final EntryParser _parser;

  /// After this many failed answers (not "no internet"), give up and let the
  /// owner fill the entry in by hand.
  static const maxAttempts = 3;

  bool _running = false;

  /// Parses every waiting item. Stops at the first "no internet". Returns
  /// how many items became ready.
  Future<int> run() async {
    if (_running) return 0;
    _running = true;
    var ready = 0;
    try {
      final waiting = [
        for (final p in await _repository.pending())
          if (!p.isReady) p,
      ];
      if (waiting.isEmpty) return 0;
      final names = [for (final p in await _repository.parties()) p.name];
      for (final item in waiting) {
        try {
          final result = await _parser.parse(
            ParseRequest(
              transcript: item.transcript,
              locale: item.origin.locale,
              currency: item.origin.currency,
              knownParties: names,
            ),
          );
          await _repository.markParsed(item.id, result);
          ready++;
        } on ParserUnavailable {
          break;
        } on Exception {
          if (item.attempts + 1 >= maxAttempts) {
            await _repository.markParsed(
              item.id,
              const ParseResult(entries: []),
            );
            ready++;
          } else {
            await _repository.markAttempt(item.id);
          }
        }
      }
    } finally {
      _running = false;
    }
    return ready;
  }
}
