import 'package:financeassignment/core/utils/fetched.dart';
import 'package:financeassignment/features/beneficiaries/domain/entities/beneficiary.dart';

abstract interface class BeneficiariesRepository {
  Future<Fetched<List<Beneficiary>>> getBeneficiaries();

  Future<Beneficiary> addBeneficiary({
    required String nickname,
    required String phoneNumber,
  });

  Future<Beneficiary> setBeneficiaryActive({
    required String id,
    required bool isActive,
  });
}
