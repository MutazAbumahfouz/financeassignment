import 'package:financeassignment/features/account/domain/entities/user.dart';
import 'package:financeassignment/features/top_up/domain/usecases/check_top_up.dart';
import 'package:flutter_test/flutter_test.dart';

int aed(int amount) => amount * 100;

TopUpRejection? check({
  required int amount,
  int balance = 5000,
  bool isVerified = false,
  int beneficiaryUsed = 0,
  int totalUsed = 0,
}) {
  return const CheckTopUp()(
    amountInFils: aed(amount),
    user: User(balanceInFils: aed(balance), isVerified: isVerified),
    beneficiaryUsedInFils: aed(beneficiaryUsed),
    totalUsedInFils: aed(totalUsed),
  );
}

void main() {
  group('balance', () {
    test('allows a top-up when the balance covers the amount and fee', () {
      expect(check(amount: 100, balance: 103), isNull);
    });

    test('rejects when the balance does not cover the fee', () {
      expect(
        check(amount: 100, balance: 102),
        TopUpRejection.insufficientBalance,
      );
    });
  });

  group('beneficiary limit', () {
    test('allows an unverified user to reach exactly AED 500', () {
      expect(check(amount: 50, beneficiaryUsed: 450, totalUsed: 450), isNull);
    });

    test('rejects an unverified user above AED 500', () {
      expect(
        check(amount: 75, beneficiaryUsed: 450, totalUsed: 450),
        TopUpRejection.beneficiaryLimitReached,
      );
    });

    test('rejects a verified user above AED 1,000', () {
      expect(
        check(
          amount: 75,
          isVerified: true,
          beneficiaryUsed: 950,
          totalUsed: 950,
        ),
        TopUpRejection.beneficiaryLimitReached,
      );
    });
  });

  test('rejects when the total for all beneficiaries is above AED 3,000', () {
    expect(
      check(
        amount: 75,
        isVerified: true,
        beneficiaryUsed: 350,
        totalUsed: 2950,
      ),
      TopUpRejection.totalLimitReached,
    );
  });
}
