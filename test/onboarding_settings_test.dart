import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('first launch shows welcome, then home after Get started', (
    tester,
  ) async {
    final prefs = await pumpApp(tester, onboarded: false);

    expect(find.text('Speak your sales. We keep the book.'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Tap to speak'), findsOneWidget);
    expect(prefs.getBool('onboarded'), isTrue);
    // The guessed currency is saved so it no longer depends on the phone.
    expect(prefs.getString('currency_code'), isNotNull);
  });

  testWidgets('choosing Urdu on welcome switches the app to Urdu', (
    tester,
  ) async {
    final prefs = await pumpApp(tester, onboarded: false);

    await tester.tap(find.text('اردو'));
    await tester.pumpAndSettle();

    expect(find.text('شروع کریں'), findsOneWidget);
    expect(prefs.getString('language_code'), 'ur');
  });

  testWidgets('currency can be changed in settings', (tester) async {
    final prefs = await pumpApp(tester, prefs: {'currency_code': 'PKR'});

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('PKR · Rs'), findsOneWidget);

    await tester.tap(find.text('Currency'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('KES'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('KES'));
    await tester.pumpAndSettle();

    expect(prefs.getString('currency_code'), 'KES');
    expect(find.textContaining('KES ·'), findsOneWidget);
  });

  testWidgets('privacy policy opens from settings', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privacy policy'));
    await tester.pumpAndSettle();

    expect(find.text('The short version'), findsOneWidget);
    expect(find.textContaining('{{'), findsNothing);
  });

  testWidgets('legal page falls back to English in the Urdu app', (
    tester,
  ) async {
    await pumpApp(tester, locale: const Locale('ur'));

    await tester.tap(find.byTooltip('ترتیبات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('شرائطِ استعمال'));
    await tester.pumpAndSettle();

    expect(find.text('یہ صفحہ فی الحال انگریزی میں ہے۔'), findsOneWidget);
    expect(find.text('Check every entry'), findsOneWidget);
    final context = tester.element(find.text('Check every entry'));
    expect(Directionality.of(context), TextDirection.ltr);
  });
}
