import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_info.dart';
import '../../l10n/app_localizations.dart';

/// The legal pages. Text lives in `assets/legal/<fileStem>_<lang>.md`;
/// the same files can be hosted for the Play Store privacy policy URL.
enum LegalDocument {
  privacy('privacy', 'privacy_policy'),
  terms('terms', 'terms_of_service');

  const LegalDocument(this.slug, this.fileStem);

  /// Used in the route, e.g. `/legal/privacy`.
  final String slug;
  final String fileStem;

  static LegalDocument fromSlug(String slug) =>
      values.firstWhere((d) => d.slug == slug, orElse: () => privacy);

  String title(AppLocalizations l10n) => switch (this) {
    privacy => l10n.privacyPolicy,
    terms => l10n.termsOfService,
  };
}

class LegalText {
  const LegalText({required this.markdown, required this.languageCode});

  final String markdown;

  /// Language the text is actually in (English when no translation exists).
  final String languageCode;
}

/// Fills `{{token}}` placeholders from [AppInfo]. Lines whose token has no
/// value (for example an empty support email) are dropped, not left blank.
String fillLegalTokens(String markdown) {
  const values = {
    'appName': AppInfo.appName,
    'developerName': AppInfo.developerName,
    'supportEmail': AppInfo.supportEmail,
    'governingLaw': AppInfo.governingLaw,
    'effectiveDate': AppInfo.legalEffectiveDate,
  };
  final lines = markdown
      .split('\n')
      .where(
        (line) => !values.entries.any(
          (e) => e.value.isEmpty && line.contains('{{${e.key}}}'),
        ),
      );
  var text = lines.join('\n');
  values.forEach((key, value) => text = text.replaceAll('{{$key}}', value));
  return text;
}

Future<LegalText> loadLegalText(
  AssetBundle bundle,
  LegalDocument document,
  String languageCode,
) async {
  Future<String> load(String lang) =>
      bundle.loadString('assets/legal/${document.fileStem}_$lang.md');
  try {
    final text = await load(languageCode);
    return LegalText(
      markdown: fillLegalTokens(text),
      languageCode: languageCode,
    );
  } catch (_) {
    // No translation yet (missing asset): fall back to English.
    final text = await load('en');
    return LegalText(markdown: fillLegalTokens(text), languageCode: 'en');
  }
}

final legalTextProvider =
    FutureProvider.family<LegalText, (LegalDocument, String)>(
      (ref, args) => loadLegalText(rootBundle, args.$1, args.$2),
    );
