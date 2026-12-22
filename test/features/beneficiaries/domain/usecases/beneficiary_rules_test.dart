import 'package:financeassignment/features/beneficiaries/domain/usecases/beneficiary_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accepts a nickname of exactly 20 characters but not 21', () {
    expect(BeneficiaryRules.isNicknameValid('a' * 20), isTrue);
    expect(BeneficiaryRules.isNicknameValid('a' * 21), isFalse);
  });

  test('rejects a nickname with only spaces', () {
    expect(BeneficiaryRules.isNicknameValid('   '), isFalse);
  });

  test('turns every way of writing a UAE mobile into one format', () {
    for (final input in [
      '0505550142',
      '050 555 0142',
      '+971 50 555 0142',
      '00971505550142',
      '971505550142',
    ]) {
      expect(
        BeneficiaryRules.normalizePhoneNumber(input),
        '+971505550142',
        reason: input,
      );
    }
  });

  test('rejects numbers that are not UAE mobiles', () {
    for (final input in ['', '12345', '043334444', '+962791234567']) {
      expect(
        BeneficiaryRules.normalizePhoneNumber(input),
        isNull,
        reason: input,
      );
    }
  });
}
