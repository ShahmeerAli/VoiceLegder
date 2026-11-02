import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/theme/app_theme.dart';
import '../../app/widgets/widgets.dart';
import '../../domain/entry.dart';
import '../../l10n/app_localizations.dart';
import 'delete_entry.dart';
import 'entry_style.dart';
import 'ledger_providers.dart';
import 'widgets/entry_tile.dart';

/// Every entry, newest first, grouped by day, with a filter by kind.
class LedgerScreen extends ConsumerStatefulWidget {
  const LedgerScreen({super.key});

  @override
  ConsumerState<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends ConsumerState<LedgerScreen> {
  EntryType? _filter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(ledgerEntriesProvider(_filter));
    final entries = visibleEntries(ref, async.value ?? const []);
    final days = _groupByDay(entries);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.screen,
                AppSpace.lg,
                AppSpace.screen,
                AppSpace.md,
              ),
              sliver: SliverToBoxAdapter(
                child: AppTopBar(title: l10n.allEntries),
              ),
            ),
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.screen,
                ),
                child: Row(
                  children: [
                    _FilterChip(
                      label: l10n.filterAll,
                      selected: _filter == null,
                      onTap: () => setState(() => _filter = null),
                    ),
                    for (final type in EntryType.values)
                      _FilterChip(
                        label: type.label(l10n),
                        selected: _filter == type,
                        onTap: () => setState(() => _filter = type),
                      ),
                  ],
                ),
              ),
            ),
            if (async.hasValue && entries.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.all(AppSpace.xxl),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    l10n.nothingHereYet,
                    textAlign: TextAlign.center,
                    style: context.text.bodyLarge,
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.screen,
                AppSpace.lg,
                AppSpace.screen,
                AppSpace.xxl,
              ),
              sliver: SliverList.builder(
                itemCount: days.length,
                itemBuilder: (context, i) => _DaySection(
                  day: days[i].$1,
                  entries: days[i].$2,
                  onDelete: (e) => deleteEntry(context, ref, e),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static List<(DateTime, List<LedgerEntry>)> _groupByDay(
    List<LedgerEntry> entries,
  ) {
    final days = <(DateTime, List<LedgerEntry>)>[];
    for (final entry in entries) {
      final t = entry.occurredAt;
      final day = DateTime(t.year, t.month, t.day);
      if (days.isEmpty || days.last.$1 != day) days.add((day, []));
      days.last.$2.add(entry);
    }
    return days;
  }
}

class _DaySection extends StatelessWidget {
  const _DaySection({
    required this.day,
    required this.entries,
    required this.onDelete,
  });

  final DateTime day;
  final List<LedgerEntry> entries;
  final void Function(LedgerEntry) onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final label = day == today
        ? l10n.today
        : day == today.subtract(const Duration(days: 1))
        ? l10n.yesterday
        : DateFormat.MMMEd(locale).format(day);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EyebrowTag(text: label),
          const SizedBox(height: AppSpace.md),
          EntryGroup(entries: entries, onDelete: onDelete),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpace.sm),
      child: Material(
        color: selected ? colors.brand : colors.shell,
        shape: StadiumBorder(side: BorderSide(color: colors.hairline)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.minTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: context.text.labelLarge?.copyWith(
                    color: selected ? colors.onBrand : colors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
