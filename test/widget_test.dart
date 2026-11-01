import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:voiceledger/app/app.dart';

void main() {
  testWidgets('home screen shows the mic prompt', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: VoiceLedgerApp()));
    await tester.pumpAndSettle();

    expect(find.text('Tap to speak'), findsOneWidget);
    expect(find.text("Today's sales"), findsOneWidget);
  });
}
