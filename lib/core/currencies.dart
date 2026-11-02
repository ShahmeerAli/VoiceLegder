import 'package:intl/intl.dart';

/// A currency the owner can pick at onboarding or in Settings.
class CurrencyOption {
  const CurrencyOption(this.code, this.name, this.regions);

  /// ISO 4217 code.
  final String code;

  /// English name, shown under the code.
  final String name;

  /// ISO 3166 country codes that use this currency, for the default guess.
  final List<String> regions;

  /// Local symbol, for example "Rs" for PKR.
  String get symbol => NumberFormat.simpleCurrency(name: code).currencySymbol;
}

/// Ordered by the markets we target first.
const currencies = [
  CurrencyOption('PKR', 'Pakistani rupee', ['PK']),
  CurrencyOption('INR', 'Indian rupee', ['IN']),
  CurrencyOption('BDT', 'Bangladeshi taka', ['BD']),
  CurrencyOption('NPR', 'Nepalese rupee', ['NP']),
  CurrencyOption('LKR', 'Sri Lankan rupee', ['LK']),
  CurrencyOption('IDR', 'Indonesian rupiah', ['ID']),
  CurrencyOption('MYR', 'Malaysian ringgit', ['MY']),
  CurrencyOption('PHP', 'Philippine peso', ['PH']),
  CurrencyOption('VND', 'Vietnamese dong', ['VN']),
  CurrencyOption('THB', 'Thai baht', ['TH']),
  CurrencyOption('KES', 'Kenyan shilling', ['KE']),
  CurrencyOption('TZS', 'Tanzanian shilling', ['TZ']),
  CurrencyOption('UGX', 'Ugandan shilling', ['UG']),
  CurrencyOption('NGN', 'Nigerian naira', ['NG']),
  CurrencyOption('GHS', 'Ghanaian cedi', ['GH']),
  CurrencyOption('ZAR', 'South African rand', ['ZA']),
  CurrencyOption('EGP', 'Egyptian pound', ['EG']),
  CurrencyOption('MAD', 'Moroccan dirham', ['MA']),
  CurrencyOption('SAR', 'Saudi riyal', ['SA']),
  CurrencyOption('AED', 'UAE dirham', ['AE']),
  CurrencyOption('TRY', 'Turkish lira', ['TR']),
  CurrencyOption('MXN', 'Mexican peso', ['MX']),
  CurrencyOption('BRL', 'Brazilian real', ['BR']),
  CurrencyOption('COP', 'Colombian peso', ['CO']),
  CurrencyOption('PEN', 'Peruvian sol', ['PE']),
  CurrencyOption('USD', 'US dollar', ['US', 'EC', 'SV']),
  CurrencyOption('EUR', 'Euro', [
    'DE', 'FR', 'ES', 'IT', 'NL', 'PT', 'IE', 'BE', 'AT', 'FI', 'GR', //
  ]),
  CurrencyOption('GBP', 'British pound', ['GB']),
];

/// Best guess for a phone's country, so most owners only confirm it.
String currencyForRegion(String? countryCode) {
  for (final option in currencies) {
    if (option.regions.contains(countryCode)) return option.code;
  }
  return 'USD';
}

CurrencyOption currencyByCode(String code) => currencies.firstWhere(
  (option) => option.code == code,
  orElse: () => CurrencyOption(code, code, const []),
);
