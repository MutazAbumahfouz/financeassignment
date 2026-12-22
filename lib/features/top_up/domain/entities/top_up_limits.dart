// amounts are in fils
abstract final class TopUpLimits {
  static const feeInFils = 300;
  static const unverifiedPerBeneficiaryInFils = 50000;
  static const verifiedPerBeneficiaryInFils = 100000;
  static const totalPerMonthInFils = 300000;
  static const optionsInFils = [500, 1000, 2000, 3000, 5000, 7500, 10000];

  static int perBeneficiaryInFils({required bool isVerified}) => isVerified
      ? verifiedPerBeneficiaryInFils
      : unverifiedPerBeneficiaryInFils;
}
