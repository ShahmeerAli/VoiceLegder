import 'package:flutter_riverpod/flutter_riverpod.dart';

/// ISO 4217 code for the shop's currency.
/// Fixed until onboarding lets the owner choose it.
final currencyCodeProvider = Provider<String>((ref) => 'PKR');
