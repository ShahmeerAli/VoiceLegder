import 'package:flutter_test/flutter_test.dart';

import 'package:voiceledger/core/config/app_info.dart';
import 'package:voiceledger/core/currencies.dart';
import 'package:voiceledger/features/legal/legal_document.dart';

void main() {
  test('fills tokens from AppInfo', () {
    final text = fillLegalTokens('By {{developerName}} for {{appName}}');
    expect(text, 'By ${AppInfo.developerName} for ${AppInfo.appName}');
  });

  test('drops lines whose token has no value', () {
    final text = fillLegalTokens('Contact\nEmail: {{supportEmail}}\nEnd');
    if (AppInfo.supportEmail.isEmpty) {
      expect(text, 'Contact\nEnd');
    } else {
      expect(text, contains(AppInfo.supportEmail));
    }
  });

  test('unknown slugs open the privacy policy', () {
    expect(LegalDocument.fromSlug('terms'), LegalDocument.terms);
    expect(LegalDocument.fromSlug('nope'), LegalDocument.privacy);
  });

  test('currency guess follows the phone region', () {
    expect(currencyForRegion('PK'), 'PKR');
    expect(currencyForRegion('KE'), 'KES');
    expect(currencyForRegion('DE'), 'EUR');
    expect(currencyForRegion(null), 'USD');
  });
}
