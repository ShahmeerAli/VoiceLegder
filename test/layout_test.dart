import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:voiceledger/app/router.dart';
import 'package:voiceledger/app/theme/app_theme.dart';
import 'package:voiceledger/data/db/drift_ledger_repository.dart';
import 'package:voiceledger/domain/entry.dart';
import 'package:voiceledger/domain/entry_draft.dart';
import 'package:voiceledger/domain/ledger_repository.dart';
import 'package:voiceledger/features/confirm/confirm_screen.dart';
import 'package:voiceledger/features/legal/legal_document.dart';

import 'helpers.dart';

/// Window sizes in logical pixels, from a small phone to a computer.
const _sizes = {
  'small phone': Size(320, 568),
  'phone on its side': Size(780, 360),
  'tablet upright': Size(800, 1280),
  'tablet on its side': Size(1280, 800),
  'computer window': Size(1920, 1080),
};

Future<void> _visit(WidgetTester tester, String route, {Object? extra}) async {
  final context = tester.element(find.byType(Scaffold).first);
  GoRouter.of(context).go(route, extra: extra);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull, reason: route);
}

/// Opens every screen in turn; fails on any overflow or layout error.
Future<void> _sweep(
  WidgetTester tester,
  Size size, {
  Locale? locale,
  double textScale = 1,
}) async {
  final db = testDatabase();
  await tester.runAsync(
    () => DriftLedgerRepository(db).saveDrafts(
      [
        const EntryDraft(
          type: EntryType.sale,
          amountMinor: 150000,
          paidMinor: 130000,
          partyName: 'Ali',
          itemText: '3 shirts',
        ),
        const EntryDraft(type: EntryType.expense, amountMinor: 20000),
      ],
      EntryOrigin(
        source: EntrySource.typed,
        locale: 'en',
        currency: 'PKR',
        occurredAt: DateTime.now(),
      ),
    ),
  );
  await pumpApp(
    tester,
    size: size,
    database: db,
    onboarded: false,
    locale: locale,
    textScale: textScale,
  );
  expect(tester.takeException(), isNull, reason: 'welcome');

  await _visit(tester, AppRoutes.home);
  await _visit(tester, AppRoutes.ledger);
  await _visit(tester, AppRoutes.customers);
  await tester.tap(find.text('Ali'));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull, reason: 'customer');
  await _visit(tester, AppRoutes.summary);
  await _visit(tester, AppRoutes.settings);
  await _visit(tester, AppRoutes.legal(LegalDocument.values.first));
  await _visit(
    tester,
    AppRoutes.confirm,
    extra: const ConfirmArgs(
      transcript: 'sold 3 shirts 500 each',
      source: EntrySource.typed,
      locale: 'en',
      drafts: [EntryDraft(type: EntryType.sale, amountMinor: 150000)],
      offline: true,
    ),
  );
  expect(find.byType(ConfirmScreen), findsOneWidget);
}

void main() {
  // Asset text loaded in one test must not be reused by the next.
  tearDown(rootBundle.clear);

  for (final MapEntry(key: name, value: size) in _sizes.entries) {
    testWidgets('every screen fits on a $name', (tester) async {
      await _sweep(tester, size);
    });
  }

  testWidgets('every screen fits in Urdu with large text on a small phone', (
    tester,
  ) async {
    await _sweep(
      tester,
      _sizes['small phone']!,
      locale: const Locale('ur'),
      textScale: 1.3,
    );
  });

  testWidgets('wide screens put the latest entries beside today', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(1280, 800));

    final mic = tester.getCenter(find.text('Tap to speak'));
    final latest = tester.getCenter(find.text('Latest entries'));
    expect(latest.dx, greaterThan(640));
    expect(mic.dx, lessThan(640));
  });

  testWidgets('tablets keep cards in a readable column', (tester) async {
    await pumpApp(tester, size: const Size(800, 1280));

    final card = tester.getRect(find.text('Latest entries'));
    expect(tester.getSize(find.byType(ListView).first).width, 800);
    expect(card.left, greaterThanOrEqualTo((800 - AppLayout.column) / 2));
  });
}
