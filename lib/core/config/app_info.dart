/// Facts about the app and its publisher, used by the legal pages and
/// Settings. Review every value before release.
abstract final class AppInfo {
  /// Working title; change here when the final name is chosen.
  static const appName = 'VoiceLedger';

  /// Publisher name shown in the privacy policy and terms.
  static const developerName = 'Pixels Pushed';

  /// Support address for the legal pages and the Settings "Contact" row.
  /// Empty hides both. Must be filled in before publishing.
  static const supportEmail = '';

  /// Country whose law governs the terms of service.
  static const governingLaw = 'Pakistan';

  /// Date the current privacy policy and terms take effect.
  static const legalEffectiveDate = '2 November 2026';
}
