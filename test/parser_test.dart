import 'package:flutter_test/flutter_test.dart';
import 'package:voiceledger/core/money.dart';
import 'package:voiceledger/data/parser/local_parser.dart';
import 'package:voiceledger/data/parser/number_words.dart';
import 'package:voiceledger/data/parser/parser_contract.dart';
import 'package:voiceledger/domain/entry.dart';
import 'package:voiceledger/domain/parsing.dart';

Map<String, Object?> validEntry([Map<String, Object?> changes = const {}]) => {
  'type': 'sale',
  'amount': 1500,
  'paid': 1300,
  'currency': null,
  'party_name': 'Ali',
  'item_text': '3 shirts',
  'quantity': 3,
  'note': null,
  'needs_review': <String>[],
  ...changes,
};

Map<String, Object?> response(List<Object?> entries) => {
  'entries': entries,
  'language_detected': 'en',
  'unparsed_text': '',
};

void main() {
  group('Money', () {
    test('converts with the currency digits', () {
      expect(Money.toMinor(500, 'PKR'), 50000);
      expect(Money.toMinor(12.5, 'USD'), 1250);
      expect(Money.toMinor(500, 'JPY'), 500);
      expect(Money.toMajor(50000, 'PKR'), 500);
      expect(Money.toMajor(1250, 'USD'), 12.5);
    });

    test('reads typed amounts in any digits', () {
      expect(Money.parseInput('1,500'), 1500);
      expect(Money.parseInput(' 12.50 '), 12.5);
      expect(Money.parseInput('۵۰۰'), 500);
      expect(Money.parseInput('abc'), isNull);
      expect(Money.parseInput('-5'), isNull);
      expect(Money.parseInput(''), isNull);
    });
  });

  group('ParserContract', () {
    test('accepts the documented example', () {
      final result = ParserContract.decode(response([validEntry()]));
      final entry = result.entries.single;
      expect(entry.type, EntryType.sale);
      expect(entry.amount, 1500);
      expect(entry.paid, 1300);
      expect(entry.partyName, 'Ali');
      expect(entry.quantity, 3);
      expect(entry.needsReview, isEmpty);
      expect(result.languageDetected, 'en');
    });

    test('marks missing type and amount for review', () {
      final result = ParserContract.decode(
        response([
          validEntry({'type': null, 'amount': null}),
        ]),
      );
      expect(
        result.entries.single.needsReview,
        containsAll([EntryField.type, EntryField.amount]),
      );
    });

    test('maps needs_review names to fields', () {
      final result = ParserContract.decode(
        response([
          validEntry({
            'needs_review': ['party_name', 'paid'],
          }),
        ]),
      );
      expect(result.entries.single.needsReview, {
        EntryField.party,
        EntryField.paid,
      });
    });

    final invalid = <String, Object?>{
      'not an object': 'hello',
      'missing key': {'entries': []},
      'extra top key': {...response([]), 'extra': 1},
      'extra entry key': response([
        validEntry({'price': 5}),
      ]),
      'unknown type': response([
        validEntry({'type': 'refund'}),
      ]),
      'negative amount': response([
        validEntry({'amount': -1}),
      ]),
      'amount as text': response([
        validEntry({'amount': '500'}),
      ]),
      'zero quantity': response([
        validEntry({'quantity': 0}),
      ]),
      'bad currency': response([
        validEntry({'currency': 'rupees'}),
      ]),
      'unknown review field': response([
        validEntry({
          'needs_review': ['mood'],
        }),
      ]),
      'too many entries': response(List.filled(21, validEntry())),
    };
    for (final MapEntry(:key, :value) in invalid.entries) {
      test('rejects $key', () {
        expect(() => ParserContract.decode(value), throwsFormatException);
      });
    }

    test('trims and clamps long text', () {
      final result = ParserContract.decode(
        response([
          validEntry({'party_name': '  ${'x' * 200}  '}),
        ]),
      );
      expect(result.entries.single.partyName!.length, 80);
    });
  });

  group('number words', () {
    num? first(String text) => findNumbers(tokenize(text)).firstOrNull?.value;

    test('reads digits and spoken numbers', () {
      expect(first('1,500 rupees'), 1500);
      expect(first('five hundred'), 500);
      expect(first('two thousand five hundred'), 2500);
      expect(first('twenty five'), 25);
      expect(first('paanch sau'), 500);
      expect(first('do hazaar'), 2000);
      expect(first('150 ribu'), 150000);
      expect(first('1.5 lakh'), 150000);
      expect(first('elfu tano'), 5000);
      expect(first('۵۰۰ روپے'), 500);
      expect(first('5k'), 5000);
    });

    test('keeps separate numbers apart', () {
      final values = findNumbers(
        tokenize('sold 3 shirts at 500 each'),
      ).map((n) => n.value);
      expect(values, [3, 500]);
    });

    test('does not read "do" as a number on its own', () {
      expect(findNumbers(tokenize('do it now')), isEmpty);
    });
  });

  group('LocalEntryParser', () {
    const parser = LocalEntryParser();
    ParsedEntry parse(String text, {List<String> known = const []}) =>
        parser.parseNow(text, knownParties: known).entries.single;

    test('English sale with credit', () {
      final e = parse(
        'Sold three shirts at five hundred each, Ali owes two hundred',
      );
      expect(e.type, EntryType.sale);
      expect(e.amount, 1500);
      expect(e.paid, 1300);
      expect(e.partyName, 'Ali');
      expect(e.quantity, 3);
      expect(e.itemText, 'shirts');
      expect(e.needsReview, isEmpty);
    });

    test('Roman Urdu payment received', () {
      final e = parse('Ali ne 500 rupay wapas diye');
      expect(e.type, EntryType.paymentReceived);
      expect(e.amount, 500);
      expect(e.partyName, 'Ali');
    });

    test('Roman Urdu expense', () {
      final e = parse('aaj 2000 ka maal kharida');
      expect(e.type, EntryType.expense);
      expect(e.amount, 2000);
      expect(e.itemText, 'maal');
      expect(e.partyName, isNull);
      expect(e.needsReview, isEmpty);
    });

    test('Roman Urdu credit given', () {
      final e = parse('Ramesh ko 300 udhaar diya');
      expect(e.type, EntryType.creditGiven);
      expect(e.amount, 300);
      expect(e.partyName, 'Ramesh');
    });

    test('Indonesian sale asks to check the total', () {
      final e = parse('Jual 2 kaos 150 ribu, Budi hutang 50 ribu');
      expect(e.type, EntryType.sale);
      expect(e.partyName, 'Budi');
      expect(e.quantity, 2);
      expect(e.itemText, 'kaos');
      // "150 ribu" may be the total or the price of each: owner decides.
      expect(e.needsReview, contains(EntryField.amount));
    });

    test('Swahili sale with price of each', () {
      final e = parse('Nimeuza viatu viwili elfu tano kila kimoja');
      expect(e.type, EntryType.sale);
      expect(e.amount, 10000);
      expect(e.quantity, 2);
      expect(e.itemText, 'viatu');
    });

    test('Urdu script sale', () {
      final e = parse('۳ قمیضیں ۵۰۰ کی بیچیں');
      expect(e.type, EntryType.sale);
      expect(e.needsReview, contains(EntryField.amount));
    });

    test('matches a known customer despite a small slip', () {
      final e = parse(
        'Saleem ko 300 udhaar diya',
        known: ['Salim Khan', 'Saleem'],
      );
      expect(e.partyName, 'Saleem');
      final slip = parse('Salem ko 300 udhaar diya', known: ['Saleem']);
      expect(slip.partyName, 'Saleem');
    });

    test('credit without a name asks for the customer', () {
      final e = parse('300 udhaar diya');
      expect(e.type, EntryType.creditGiven);
      expect(e.partyName, isNull);
      expect(e.needsReview, contains(EntryField.party));
    });

    test('unclear speech is all marked for review', () {
      final e = parse('hello there');
      expect(e.type, isNull);
      expect(e.amount, isNull);
      expect(e.needsReview, containsAll([EntryField.type, EntryField.amount]));
    });

    test('empty transcript gives no entries', () {
      expect(parser.parseNow('  ').entries, isEmpty);
    });
  });
}
