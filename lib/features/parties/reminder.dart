import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/money.dart';
import '../../core/phone.dart';
import '../../domain/entry.dart';
import '../../l10n/app_localizations.dart';

/// The polite message sent to a customer who owes money.
String reminderText(
  BuildContext context, {
  required Party party,
  required int balanceMinor,
  required String currency,
}) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final amount = '$currency ${Money.format(balanceMinor, currency, locale)}';
  return AppLocalizations.of(context).reminderMessage(party.name, amount);
}

/// Opens WhatsApp with the reminder for the customer's number. Without a
/// usable number (or without WhatsApp), opens the share sheet so the owner
/// can pick the app and the contact.
Future<void> sendReminder(
  BuildContext context,
  WidgetRef ref, {
  required Party party,
  required int balanceMinor,
  required String currency,
}) async {
  final outbound = ref.read(outboundProvider);
  final text = reminderText(
    context,
    party: party,
    balanceMinor: balanceMinor,
    currency: currency,
  );
  final region = WidgetsBinding.instance.platformDispatcher.locale.countryCode;
  final number = party.phone == null
      ? null
      : whatsAppNumber(party.phone!, region);
  if (number != null) {
    final opened = await outbound.openExternal(
      Uri.https('wa.me', '/$number', {'text': text}),
    );
    if (opened) return;
  }
  await outbound.shareText(text);
}
