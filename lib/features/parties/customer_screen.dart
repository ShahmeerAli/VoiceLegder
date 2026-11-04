import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme/app_theme.dart';
import '../../app/widgets/widgets.dart';
import '../../domain/entry.dart';
import '../../domain/entry_draft.dart';
import '../../domain/ledger_math.dart';
import '../../domain/ledger_repository.dart';
import '../../l10n/app_localizations.dart';
import '../confirm/confirm_screen.dart';
import '../ledger/delete_entry.dart';
import '../ledger/widgets/entry_tile.dart';
import '../settings/settings_controller.dart';
import '../settings/widgets/settings_group.dart';
import 'customers_screen.dart' show balanceStatus;
import 'party_providers.dart';
import 'reminder.dart';

/// One customer: balance, phone, reminder, quick entries and history.
class CustomerScreen extends ConsumerWidget {
  const CustomerScreen({super.key, required this.partyId});

  final String partyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final currency = ref.watch(currencyCodeProvider);
    final party = ref.watch(partyProvider(partyId));
    final entries = visibleEntries(
      ref,
      ref.watch(entriesOfPartyProvider(partyId)),
    );

    if (party == null) {
      return const Scaffold(body: SafeArea(child: SizedBox.expand()));
    }
    final balance = owedBy(entries);
    final status = balanceStatus(context, balance, currency);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.screen,
            AppSpace.lg,
            AppSpace.screen,
            AppSpace.xxxl,
          ),
          children: [
            AppTopBar(
              title: party.name,
              trailing: RoundIconButton(
                icon: RemixIcons.pencil_line,
                tooltip: l10n.changeName,
                onPressed: () => _rename(context, ref, party),
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            BezelCard(
              coreColor: colors.heroSurface,
              highlightColor: colors.onHero.withValues(alpha: 0.08),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (balance > 0
                            ? l10n.owesYou
                            : balance < 0
                            ? l10n.paidAhead
                            : l10n.settled)
                        .toUpperCase(),
                    style: context.textStyles.eyebrow.copyWith(
                      color: colors.onHeroMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  AmountText(
                    amountMinor: balance.abs(),
                    currencyCode: currency,
                    style: context.textStyles.amountHero.copyWith(
                      color: colors.onHero,
                    ),
                    codeStyle: context.textStyles.eyebrow.copyWith(
                      color: colors.accent,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            if (balance > 0) ...[
              PillButton(
                label: l10n.sendReminder,
                icon: RemixIcons.whatsapp_line,
                expand: true,
                onPressed: () => sendReminder(
                  context,
                  ref,
                  party: party,
                  balanceMinor: balance,
                  currency: currency,
                ),
              ),
              const SizedBox(height: AppSpace.md),
            ],
            Row(
              children: [
                Expanded(
                  child: PillButton(
                    label: l10n.typePayment,
                    icon: RemixIcons.refund_2_line,
                    variant: PillVariant.quiet,
                    expand: true,
                    onPressed: () => _newEntry(
                      context,
                      party,
                      EntryDraft(
                        type: EntryType.paymentReceived,
                        partyName: party.name,
                        amountMinor: balance > 0 ? balance : null,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: PillButton(
                    label: l10n.typeCredit,
                    icon: RemixIcons.hand_coin_line,
                    variant: PillVariant.quiet,
                    expand: true,
                    onPressed: () => _newEntry(
                      context,
                      party,
                      EntryDraft(
                        type: EntryType.creditGiven,
                        partyName: party.name,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xl),
            SettingsGroup(
              label: l10n.phoneNumber,
              rows: [
                SettingsRow(
                  icon: RemixIcons.phone_line,
                  title: party.phone ?? l10n.addPhone,
                  onTap: () => _editPhone(context, ref, party),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xxl),
            Row(
              children: [
                Expanded(child: EyebrowTag(text: l10n.history)),
                const SizedBox(width: AppSpace.md),
                Text(
                  status.$1,
                  style: context.text.labelLarge?.copyWith(color: status.$2),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            if (entries.isEmpty)
              Text(l10n.nothingHereYet, style: context.text.bodyLarge)
            else
              EntryGroup(
                entries: entries,
                onDelete: (e) => deleteEntry(context, ref, e),
              ),
          ],
        ),
      ),
    );
  }

  void _newEntry(BuildContext context, Party party, EntryDraft draft) {
    context.push(
      AppRoutes.confirm,
      extra: ConfirmArgs(
        source: EntrySource.typed,
        locale: Localizations.localeOf(context).toLanguageTag(),
        drafts: [draft],
        partyNames: [party.name],
      ),
    );
  }

  Future<void> _editPhone(
    BuildContext context,
    WidgetRef ref,
    Party party,
  ) async {
    final l10n = AppLocalizations.of(context);
    final text = await showTextInputSheet(
      context,
      title: l10n.phoneNumber,
      initial: party.phone,
      hint: l10n.phoneHint,
      keyboardType: TextInputType.phone,
      maxLength: 24,
    );
    if (text == null) return;
    await ref
        .read(ledgerRepositoryProvider)
        .updateParty(party.id, name: party.name, phone: text);
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, Party party) async {
    final l10n = AppLocalizations.of(context);
    final text = await showTextInputSheet(
      context,
      title: l10n.changeName,
      initial: party.name,
      hint: l10n.partyHint,
    );
    if (text == null || text.isEmpty || text == party.name) return;
    try {
      await ref
          .read(ledgerRepositoryProvider)
          .updateParty(party.id, name: text, phone: party.phone);
    } on DuplicatePartyName {
      if (context.mounted) showMessage(context, l10n.nameTaken);
    }
  }
}
