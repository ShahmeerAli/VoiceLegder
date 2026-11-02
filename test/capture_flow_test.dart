import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voiceledger/app/widgets/widgets.dart';
import 'package:voiceledger/data/db/app_database.dart';
import 'package:voiceledger/data/db/drift_ledger_repository.dart';
import 'package:voiceledger/domain/entry.dart';
import 'package:voiceledger/data/speech/speech_service.dart';

import 'helpers.dart';

/// The amounts shown on screen, as their screen-reader labels.
List<String> amountsOnScreen(WidgetTester tester) => [
  for (final w in tester.widgetList<AmountText>(find.byType(AmountText)))
    '${w.amountMinor} ${w.currencyCode}',
];

/// Reads the database outside the test's fake clock.
Future<List<LedgerEntry>> savedEntries(
  WidgetTester tester,
  AppDatabase db,
) async => (await tester.runAsync(
  () => DriftLedgerRepository(db).watchEntries().first,
))!;

Future<void> typeEntry(WidgetTester tester, String text) async {
  await tester.tap(find.text('Type instead'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), text);
  await tester.tap(find.text('Done'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('typed sale is confirmed, saved, and can be undone', (
    tester,
  ) async {
    final db = testDatabase();
    await pumpApp(tester, database: db);

    await typeEntry(tester, 'Sold 3 shirts at 500 each');
    expect(find.text('Check and save'), findsOneWidget);
    expect(find.text('Sold 3 shirts at 500 each'), findsOneWidget);
    expect(find.text('Sale'), findsOneWidget);
    expect(find.text('shirts'), findsOneWidget);

    await tester.tap(find.text('Save entry'));
    await tester.pumpAndSettle();

    // Back home: the entry and today's total are there.
    expect(find.text('Entry saved.'), findsOneWidget);
    expect(find.text('shirts'), findsOneWidget);
    expect(amountsOnScreen(tester), contains('150000 PKR'));
    expect((await savedEntries(tester, db)).single.amountMinor, 150000);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('shirts'), findsNothing);
    expect(await savedEntries(tester, db), isEmpty);
  });

  testWidgets('credit without a name cannot be saved until a name is added', (
    tester,
  ) async {
    await pumpApp(tester);

    await typeEntry(tester, '300 udhaar diya');
    expect(find.text('Credit given'), findsOneWidget);
    expect(find.text('Add who owes this money.'), findsOneWidget);

    // Save is disabled.
    await tester.tap(find.text('Save entry'));
    await tester.pumpAndSettle();
    expect(find.text('Check and save'), findsOneWidget);

    await tester.tap(find.text('Customer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Ramesh');
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Ramesh owes 300'), findsOneWidget);

    await tester.tap(find.text('Save entry'));
    await tester.pumpAndSettle();
    expect(find.text('Entry saved.'), findsOneWidget);
    expect(find.text('Ramesh'), findsOneWidget);
  });

  testWidgets('voice entry asks about the mic once, then listens', (
    tester,
  ) async {
    final speech = FakeSpeechService(words: 'Ali ne 500 rupay wapas diye');
    final prefs = await pumpApp(tester, speech: speech);

    await tester.tap(find.byType(MicButton));
    await tester.pumpAndSettle();
    expect(find.text('Speak instead of typing'), findsOneWidget);
    await tester.tap(find.text('Allow microphone'));
    await tester.pumpAndSettle();

    expect(prefs.getBool('mic_explained'), isTrue);
    expect(speech.lastLocaleId, 'en_US');
    expect(find.text('Check and save'), findsOneWidget);
    expect(find.text('Payment received'), findsOneWidget);
    expect(find.text('Ali'), findsOneWidget);
  });

  testWidgets('when the mic is refused the owner is told and can type', (
    tester,
  ) async {
    final speech = FakeSpeechService(readiness: SpeechReadiness.noPermission);
    await pumpApp(tester, speech: speech, prefs: {'mic_explained': true});

    await tester.tap(find.byType(MicButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('microphone is off'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Type instead'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Type what happened'), findsOneWidget);
  });

  testWidgets('heard nothing offers to try again', (tester) async {
    final speech = FakeSpeechService(failure: SpeechFailure.noMatch);
    await pumpApp(tester, speech: speech, prefs: {'mic_explained': true});

    await tester.tap(find.byType(MicButton));
    await tester.pumpAndSettle();
    expect(find.text("Didn't hear that"), findsOneWidget);

    speech
      ..failure = null
      ..words = 'aaj 2000 ka maal kharida';
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Expense'), findsOneWidget);
  });

  testWidgets('swiping an entry deletes it with undo', (tester) async {
    await pumpApp(tester);
    await typeEntry(tester, 'Sold 2 caps 400');
    // Two numbers without "each": the amount is marked for checking.
    expect(find.text('Please check'), findsWidgets);
    await tester.tap(find.text('Save entry'));
    await tester.pumpAndSettle();

    await tester.drag(find.text('caps'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('caps'), findsNothing);
    expect(find.text('Entry deleted.'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('caps'), findsOneWidget);
  });

  testWidgets('leaving with unsaved entries asks first', (tester) async {
    await pumpApp(tester);
    await typeEntry(tester, 'Sold 3 shirts at 500 each');

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(find.text('Tap to speak'), findsOneWidget);
    expect(find.text('shirts'), findsNothing);
  });
}
