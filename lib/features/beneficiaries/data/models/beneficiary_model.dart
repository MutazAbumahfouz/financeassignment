import 'package:financeassignment/features/beneficiaries/domain/entities/beneficiary.dart';

class BeneficiaryModel extends Beneficiary {
  const BeneficiaryModel({
    required super.id,
    required super.nickname,
    required super.phoneNumber,
    required super.isActive,
    required super.toppedUpAmountByFils,
  });

  factory BeneficiaryModel.fromJson(Map<String, dynamic> json) {
    return BeneficiaryModel(
      id: json['id'] as String,
      nickname: json['nickname'] as String,
      phoneNumber: json['phoneNumber'] as String,
      isActive: json['isActive'] as bool,
      toppedUpAmountByFils: json['usedThisMonthInFils'] as int,
    );
  }
}
