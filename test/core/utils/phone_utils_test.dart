import 'package:aruna/core/utils/phone_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizePhone', () {
    test('keeps 77001234567 as is', () {
      expect(normalizePhone('77001234567'), '77001234567');
    });

    test('adds 7 prefix for +77001234567', () {
      expect(normalizePhone('+77001234567'), '77001234567');
    });

    test('converts 87001234567 to 77001234567', () {
      expect(normalizePhone('87001234567'), '77001234567');
    });

    test('adds 7 for 10 digits starting with 7', () {
      expect(normalizePhone('7001234567'), '77001234567');
    });

    test('strips non-digits', () {
      expect(normalizePhone(' 7700 123 45 67 '), '77001234567');
    });

    test('returns original for empty', () {
      expect(normalizePhone(''), '');
    });
  });
}
