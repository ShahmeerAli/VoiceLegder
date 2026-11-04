import 'package:flutter_test/flutter_test.dart';
import 'package:voiceledger/core/phone.dart';

void main() {
  test('international numbers keep their country code', () {
    expect(whatsAppNumber('+92 300 1234567', 'ID'), '923001234567');
    expect(whatsAppNumber('0092-300-1234567', null), '923001234567');
  });

  test('local numbers get the phone country code', () {
    expect(whatsAppNumber('0300-1234567', 'PK'), '923001234567');
    expect(whatsAppNumber('0812 3456 7890', 'ID'), '6281234567890');
    expect(whatsAppNumber('923001234567', 'PK'), '923001234567');
  });

  test('Urdu digits are understood', () {
    expect(whatsAppNumber('۰۳۰۰۱۲۳۴۵۶۷', 'PK'), '923001234567');
  });

  test('unusable numbers give null', () {
    expect(whatsAppNumber('', 'PK'), isNull);
    expect(whatsAppNumber('12345', 'PK'), isNull);
    expect(whatsAppNumber('0300 1234567', 'ZZ'), isNull);
    expect(whatsAppNumber('call me', 'PK'), isNull);
  });
}
