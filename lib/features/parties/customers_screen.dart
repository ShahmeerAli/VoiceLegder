import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:remixicon/remixicon.dart';

import '../../app/router.dart';
import '../../app/theme/app_theme.dart';
import '../../app/widgets/widgets.dart';
import '../../core/money.dart';
import '../../domain/ledger_math.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/ledger_providers.dart';
import '../settings/settings_controller.dart';
import 'party_providers.dart';

/// Every customer with what they owe, those who owe most first.
class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  /// Show the search box only once the list is long enough to need it.
  static const _searchFrom = 7;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final currency = ref.watch(currencyCodeProvider);
    final balances = ref.watch(customerBalancesProvider);
    final owed = ref.watch(totalOwedProvider);
    final all = balances ?? const <PartyBalance>[];
    final owing = all.where((b) => b.balanceMinor > 0).length;
    final query = _query.trim().toLowerCase();
    final shown = query.isEmpty
        ? all
        : all.where((b) => b.party.name.toLowerCase().contains(query)).toList();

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
            AppTopBar(title: l10n.customersTitle),
            const SizedBox(height: AppSpace.xl),
            BezelCard(
              coreColor: colors.heroSurface,
              highlightColor: colors.onHero.withValues(alpha: 0.08),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.owedToYou.toUpperCase(),
                    style: context.textStyles.eyebrow.copyWith(
                      color: colors.onHeroMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  AmountText(
                    amountMinor: owed,
                    currencyCode: currency,
                    style: context.textStyles.amountHero.copyWith(
                      color: colors.onHero,
                    ),
                    codeStyle: context.textStyles.eyebrow.copyWith(
                      color: colors.accent,
                    ),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    l10n.customersOweCount(owing),
                    style: context.text.bodyMedium?.copyWith(
                      color: colors.onHeroMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            if (all.length >= _searchFrom) ...[
              TextField(
                onChanged: (text) => setState(() => _query = text),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.searchCustomers,
                  prefixIcon: const Icon(RemixIcons.search_line),
                  filled: true,
                  fillColor: colors.shell,
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.tileAll,
                    borderSide: BorderSide(color: colors.hairline),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppRadius.tileAll,
                    borderSide: BorderSide(color: colors.hairline),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.lg),
            ],
            if (balances != null && all.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpace.xl),
                child: Text(
                  l10n.noCustomersYet,
                  textAlign: TextAlign.center,
                  style: context.text.bodyLarge,
                ),
              )
            else if (shown.isNotEmpty)
              BezelCard(
                padding: EdgeInsets.zero,
                child: ClipRRect(
                  borderRadius: AppRadius.bezelInnerAll,
                  child: Column(
                    children: [
                      for (var i = 0; i < shown.length; i++) ...[
                        if (i > 0)
                          Divider(
                            height: 1,
                            indent: AppSpace.lg,
                            endIndent: AppSpace.lg,
                            color: colors.hairline,
                          ),
                        CustomerTile(balance: shown[i], currency: currency),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One customer: name, last activity and balance.
class CustomerTile extends StatelessWidget {
  const CustomerTile({
    super.key,
    required this.balance,
    required this.currency,
  });

  final PartyBalance balance;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final name = balance.party.name;
    final status = balanceStatus(context, balance.balanceMinor, currency);

    return InkWell(
      onTap: () => context.push(AppRoutes.customer(balance.party.id)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.md,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: colors.shell,
                child: Text(
                  name.characters.first.toUpperCase(),
                  style: context.text.titleMedium?.copyWith(
                    color: colors.accent,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat.MMMd(locale).format(balance.lastActivity),
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Flexible(
                child: Text(
                  status.$1,
                  textAlign: TextAlign.end,
                  style: context.text.labelLarge?.copyWith(color: status.$2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Owes PKR 500", "Settled" or "Paid ahead PKR 200", with its colour.
(String, Color) balanceStatus(
  BuildContext context,
  int balanceMinor,
  String currency,
) {
  final l10n = AppLocalizations.of(context);
  final colors = context.colors;
  final locale = Localizations.localeOf(context).toLanguageTag();
  String amount(int minor) => Money.format(minor, currency, locale);
  if (balanceMinor > 0) {
    return (l10n.owesAmount(amount(balanceMinor)), colors.owed);
  }
  if (balanceMinor < 0) {
    return (l10n.paidAheadAmount(amount(-balanceMinor)), colors.moneyIn);
  }
  return (l10n.settled, colors.textSecondary);
}
