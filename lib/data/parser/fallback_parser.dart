import '../../domain/parsing.dart';

/// Tries the [primary] parser first; if it throws [ParserUnavailable],
/// falls back to [fallback] so the owner always gets *something* to
/// confirm, even offline.
class FallbackEntryParser implements EntryParser {
  const FallbackEntryParser({
    required this.primary,
    required this.fallback,
  });

  final EntryParser primary;
  final EntryParser fallback;

  @override
  Future<ParseResult> parse(ParseRequest request) async {
    try {
      return await primary.parse(request);
    } on ParserUnavailable {
      return fallback.parse(request);
    }
  }
}
