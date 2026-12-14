import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/core/format/money.dart';

void main() {
  test('formats decimal strings and numbers as whole shillings', () {
    expect(formatTzs('12500.00'), 'TZS 12,500');
    expect(formatTzs(12500), 'TZS 12,500');
    expect(formatTzs('0.00'), 'TZS 0');
    expect(formatTzs('1234567.00'), 'TZS 1,234,567');
  });

  test('rounds half up', () {
    expect(formatTzs('999.50'), 'TZS 1,000');
    expect(formatTzs('999.49'), 'TZS 999');
    expect(parseTzs('9500.00'), 9500);
  });

  test('invalid or null gives a dash', () {
    expect(formatTzs(null), 'TZS —');
    expect(formatTzs('abc'), 'TZS —');
    expect(formatTzs(''), 'TZS —');
    expect(parseTzs(null), isNull);
  });
}
