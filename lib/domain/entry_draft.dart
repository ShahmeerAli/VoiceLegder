import 'entry.dart';
import 'ledger_math.dart';
import 'parsing.dart';

/// Something the owner must fix before an entry can be saved.
enum DraftProblem { missingType, missingAmount, paidTooHigh, missingParty }

/// An entry being checked on the confirm card. Money is in minor units.
class EntryDraft {
  const EntryDraft({
    this.type,
    this.amountMinor,
    this.paidMinor,
    this.partyName,
    this.itemText,
    this.quantity,
    this.note,
    this.needsReview = const {},
  });

  /// Converts a parser result. [toMinor] turns major units into minor units
  /// of the shop currency.
  factory EntryDraft.fromParsed(ParsedEntry parsed, int Function(num) toMinor) {
    final review = {...parsed.needsReview};
    if (parsed.type == null) review.add(EntryField.type);
    if (parsed.amount == null) review.add(EntryField.amount);
    return EntryDraft(
      type: parsed.type,
      amountMinor: parsed.amount == null ? null : toMinor(parsed.amount!),
      paidMinor: parsed.paid == null ? null : toMinor(parsed.paid!),
      partyName: _clean(parsed.partyName),
      itemText: _clean(parsed.itemText),
      quantity: parsed.quantity?.toDouble(),
      note: _clean(parsed.note),
      needsReview: review,
    );
  }

  final EntryType? type;
  final int? amountMinor;

  /// Null means "use the default for the type" (see [defaultPaidMinor]).
  final int? paidMinor;
  final String? partyName;
  final String? itemText;
  final double? quantity;
  final String? note;

  /// Fields the parser was unsure about; highlighted until the owner edits them.
  final Set<EntryField> needsReview;

  /// The paid amount that will be saved.
  int? get effectivePaidMinor {
    if (type == null || amountMinor == null) return paidMinor;
    if (!type!.hasPaidAmount) return defaultPaidMinor(type!, amountMinor!);
    return paidMinor ?? defaultPaidMinor(type!, amountMinor!);
  }

  /// What the customer still owes from this entry alone.
  int get owedMinor {
    final amount = amountMinor ?? 0;
    return switch (type) {
      EntryType.sale => (amount - (effectivePaidMinor ?? amount)).clamp(
        0,
        amount,
      ),
      EntryType.creditGiven => amount,
      _ => 0,
    };
  }

  bool get needsParty => (type?.needsParty ?? false) || owedMinor > 0;

  List<DraftProblem> get problems => [
    if (type == null) DraftProblem.missingType,
    if (amountMinor == null || amountMinor! <= 0) DraftProblem.missingAmount,
    if (type?.hasPaidAmount == true &&
        amountMinor != null &&
        (effectivePaidMinor ?? 0) > amountMinor!)
      DraftProblem.paidTooHigh,
    if (needsParty && (partyName == null || partyName!.isEmpty))
      DraftProblem.missingParty,
  ];

  bool get isReady => problems.isEmpty;

  bool isUncertain(EntryField field) => needsReview.contains(field);

  /// Copies with changes. Pass a function to set a nullable field, so
  /// `paidMinor: () => null` clears it. Edited fields stop being uncertain.
  EntryDraft copyWith({
    EntryType? type,
    int? Function()? amountMinor,
    int? Function()? paidMinor,
    String? Function()? partyName,
    String? Function()? itemText,
    double? Function()? quantity,
    String? Function()? note,
  }) {
    final review = {...needsReview};
    if (type != null) review.remove(EntryField.type);
    if (amountMinor != null) review.remove(EntryField.amount);
    if (paidMinor != null) review.remove(EntryField.paid);
    if (partyName != null) review.remove(EntryField.party);
    if (itemText != null) review.remove(EntryField.item);
    if (quantity != null) review.remove(EntryField.quantity);
    return EntryDraft(
      type: type ?? this.type,
      amountMinor: amountMinor != null ? amountMinor() : this.amountMinor,
      paidMinor: paidMinor != null ? paidMinor() : this.paidMinor,
      partyName: partyName != null ? _clean(partyName()) : this.partyName,
      itemText: itemText != null ? _clean(itemText()) : this.itemText,
      quantity: quantity != null ? quantity() : this.quantity,
      note: note != null ? _clean(note()) : this.note,
      needsReview: review,
    );
  }

  static String? _clean(String? text) {
    final trimmed = text?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
