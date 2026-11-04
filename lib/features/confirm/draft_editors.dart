import 'package:flutter/material.dart';

import '../../app/widgets/widgets.dart';
import '../../core/money.dart';
import '../../domain/entry.dart';
import '../../domain/entry_draft.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/entry_style.dart';

/// Opens the right editor for one field of a draft and returns the changed
/// draft, or null if the owner closed the editor.
class DraftEditors {
  const DraftEditors({
    required this.context,
    required this.currency,
    required this.partyNames,
  });

  final BuildContext context;
  final String currency;
  final List<String> partyNames;

  AppLocalizations get _l10n => AppLocalizations.of(context);

  Future<EntryDraft?> type(EntryDraft draft) async {
    final picked = await showOptionSheet<EntryType?>(
      context,
      title: _l10n.fieldType,
      selected: draft.type,
      options: [
        for (final type in EntryType.values)
          SheetOption(
            value: type,
            label: type.label(_l10n),
            detail: type.hint(_l10n),
          ),
      ],
    );
    return picked == null ? null : draft.copyWith(type: picked);
  }

  Future<EntryDraft?> amount(EntryDraft draft) async {
    final value = await _money(_l10n.fieldAmount, draft.amountMinor);
    if (value == null) return null;
    return draft.copyWith(amountMinor: () => value.minor);
  }

  /// Empty input means "use the default" (fully paid for sales/expenses).
  Future<EntryDraft?> paid(EntryDraft draft) async {
    final value = await _money(_l10n.fieldPaid, draft.effectivePaidMinor);
    if (value == null) return null;
    return draft.copyWith(paidMinor: () => value.minor);
  }

  Future<EntryDraft?> party(EntryDraft draft) async {
    final text = await showTextInputSheet(
      context,
      title: draft.type == EntryType.expense
          ? _l10n.fieldPaidTo
          : _l10n.fieldCustomer,
      initial: draft.partyName,
      hint: _l10n.partyHint,
      suggestions: partyNames,
    );
    if (text == null) return null;
    return draft.copyWith(partyName: () => text);
  }

  Future<EntryDraft?> item(EntryDraft draft) async {
    final text = await showTextInputSheet(
      context,
      title: _l10n.fieldItem,
      initial: draft.itemText,
      hint: _l10n.itemHint,
    );
    if (text == null) return null;
    return draft.copyWith(itemText: () => text);
  }

  Future<EntryDraft?> quantity(EntryDraft draft) async {
    final text = await showTextInputSheet(
      context,
      title: _l10n.fieldQuantity,
      initial: draft.quantity == null ? null : _plain(draft.quantity!),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validate: (t) =>
          (Money.parseInput(t) ?? 0) > 0 ? null : _l10n.invalidNumber,
      maxLength: 12,
    );
    if (text == null) return null;
    final value = Money.parseInput(text)?.toDouble();
    return draft.copyWith(quantity: () => value);
  }

  /// Returns a wrapper so "cleared" (null minor) differs from "closed".
  Future<({int? minor})?> _money(String title, int? current) async {
    final text = await showTextInputSheet(
      context,
      title: title,
      initial: current == null ? null : Money.plain(current, currency),
      hint: currency,
      keyboardType: TextInputType.numberWithOptions(
        decimal: Money.digits(currency) > 0,
      ),
      validate: (t) => Money.parseInput(t) == null ? _l10n.invalidNumber : null,
      maxLength: 16,
    );
    if (text == null) return null;
    final major = Money.parseInput(text);
    return (minor: major == null ? null : Money.toMinor(major, currency));
  }

  static String _plain(double value) =>
      value == value.truncate() ? value.truncate().toString() : '$value';
}
