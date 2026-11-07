import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:remixicon/remixicon.dart';

import '../../app/router.dart';
import '../../app/theme/app_theme.dart';
import '../../app/widgets/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/delete_entry.dart';
import '../ledger/ledger_providers.dart';
import '../ledger/widgets/entry_tile.dart';
import '../settings/settings_controller.dart';
import '../../app/providers.dart';
import '../../domain/ledger_repository.dart';
import 'capture_flow.dart';
import 'pending_providers.dart';
import 'widgets/capture_dock.dart';
import 'widgets/empty_ledger.dart';
import 'widgets/pending_card.dart';
import 'widgets/today_card.dart';

/// Main screen: today's totals, the latest entries, and the capture dock.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: AppMotion.reveal,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _reveal.value = 1;
    } else {
      _reveal.forward();
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  Widget _reveals(int index, Widget child) =>
      StaggeredReveal(animation: _reveal, index: index, child: child);

  void _deletePending(PendingParse item) {
    final repository = ref.read(ledgerRepositoryProvider);
    final hidden = ref.read(hiddenEntriesProvider.notifier);
    hidden.hide(item.id);
    repository.deletePending(item.id);
    showUndoSnackBar(
      context,
      message: AppLocalizations.of(context).entryDeleted,
      onUndo: () async {
        await repository.restorePending(item);
        hidden.show(item.id);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currency = ref.watch(currencyCodeProvider);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.MMMEd(locale).format(DateTime.now());
    final totals = ref.watch(todayTotalsProvider);
    final owed = ref.watch(totalOwedProvider);
    final recent = ref.watch(recentEntriesProvider);
    final entries = visibleEntries(ref, recent.value ?? const []);
    final flow = CaptureFlow(context, ref);
    ref.watch(pendingRunnerProvider);
    final hidden = ref.watch(hiddenEntriesProvider);
    final pending = <PendingParse>[
      for (final p in ref.watch(pendingItemsProvider).value ?? const [])
        if (!hidden.contains(p.id)) p,
    ];

    final overview = <Widget>[
      _reveals(
        0,
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: EyebrowTag(text: date),
              ),
            ),
            const SizedBox(width: AppSpace.md),
            RoundIconButton(
              icon: RemixIcons.settings_3_line,
              tooltip: l10n.settingsTitle,
              onPressed: () => context.push(AppRoutes.settings),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpace.lg),
      _reveals(1, Text(l10n.homeHeadline, style: context.text.headlineLarge)),
      const SizedBox(height: AppSpace.xl),
      _reveals(
        2,
        TodayCard(
          currencyCode: currency,
          salesMinor: totals.salesMinor,
          cashInMinor: totals.cashInMinor,
          expensesMinor: totals.expensesMinor,
          owedMinor: owed,
        ),
      ),
      const SizedBox(height: AppSpace.md),
      _reveals(
        2,
        Row(
          children: [
            Expanded(
              child: PillButton(
                label: l10n.customersTitle,
                icon: RemixIcons.team_line,
                variant: PillVariant.quiet,
                compact: true,
                expand: true,
                onPressed: () => context.push(AppRoutes.customers),
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: PillButton(
                label: l10n.summaryTitle,
                icon: RemixIcons.bar_chart_2_line,
                variant: PillVariant.quiet,
                compact: true,
                expand: true,
                onPressed: () => context.push(AppRoutes.summary),
              ),
            ),
          ],
        ),
      ),
    ];

    final activity = <Widget>[
      if (pending.isNotEmpty) ...[
        Text(l10n.saidOffline, style: context.text.titleLarge),
        const SizedBox(height: AppSpace.lg),
        PendingCard(
          items: pending,
          onOpen: flow.openPending,
          onDelete: (p) => _deletePending(p),
        ),
        const SizedBox(height: AppSpace.xxl),
      ],
      _reveals(
        3,
        Row(
          children: [
            Expanded(
              child: Text(l10n.latestEntries, style: context.text.titleLarge),
            ),
            if (entries.isNotEmpty)
              TextButton(
                onPressed: () => context.push(AppRoutes.ledger),
                child: Text(l10n.seeAll),
              ),
          ],
        ),
      ),
      const SizedBox(height: AppSpace.lg),
      _reveals(
        4,
        // The empty card also covers the first, very short load.
        entries.isEmpty
            ? const EmptyLedger()
            : EntryGroup(
                entries: entries,
                onDelete: (e) => deleteEntry(context, ref, e),
              ),
      ),
    ];

    // The dock is a little wider than the content column, like a tray.
    Widget dock(double side) => _reveals(
      5,
      SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: AppSpace.md),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: CaptureDock(onSpeak: flow.speak, onType: flow.type),
        ),
      ),
    );
    const trayOverhang = AppSpace.screen - AppSpace.md;

    if (AppLayout.isExpanded(context)) {
      // Tablets and computers: today and the mic on one side, the latest
      // entries on the other, so neither stretches across the screen.
      const top = EdgeInsets.only(top: AppSpace.xl, bottom: AppSpace.xxl);
      return Scaffold(
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppLayout.twoPane),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.xxl),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: [
                          Expanded(
                            child: ListView(padding: top, children: overview),
                          ),
                          dock(0),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.xxl),
                    Expanded(
                      flex: 6,
                      child: ListView(padding: top, children: activity),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: AppLayout.page(
                  context,
                  top: AppSpace.xl,
                  bottom: AppSpace.xxl,
                ),
                children: [
                  ...overview,
                  const SizedBox(height: AppSpace.xxl),
                  ...activity,
                ],
              ),
            ),
            dock(AppLayout.gutter(context) - trayOverhang),
          ],
        ),
      ),
    );
  }
}
