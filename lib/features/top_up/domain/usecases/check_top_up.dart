import 'package:financeassignment/features/account/domain/entities/user.dart';
import 'package:financeassignment/features/top_up/domain/entities/top_up_limits.dart';

enum TopUpRejection {
  totalLimitReached,
  beneficiaryLimitReached,
  insufficientBalance,
}

// null means top up check is passed

class CheckTopUp {
  const CheckTopUp();

  TopUpRejection? call({
    required int amountInFils,
    required User user,
    required int beneficiaryUsedInFils,
    required int totalUsedInFils,
  }) {
    final beneficiaryLimit = TopUpLimits.perBeneficiaryInFils(
      isVerified: user.isVerified,
    );

    if (totalUsedInFils + amountInFils > TopUpLimits.totalPerMonthInFils) {
      return TopUpRejection.totalLimitReached;
    }
    if (beneficiaryUsedInFils + amountInFils > beneficiaryLimit) {
      return TopUpRejection.beneficiaryLimitReached;
    }
    if (amountInFils + TopUpLimits.feeInFils > user.balanceInFils) {
      return TopUpRejection.insufficientBalance;
    }
    return null;
  }
}
