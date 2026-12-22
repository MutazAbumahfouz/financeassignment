import 'package:financeassignment/core/utils/digits_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formats fils as dirhams', () {
    expect(formatFils(500), 'AED 5');
    expect(formatFils(12050), 'AED 120.50');
    expect(formatFils(12005), 'AED 120.05');
    expect(formatFils(300000), 'AED 3,000');
  });

  test('adds spaces to a UAE phone number', () {
    expect(formatPhoneNumber('+971505550142'), '+971 50 555 0142');
  });
}
