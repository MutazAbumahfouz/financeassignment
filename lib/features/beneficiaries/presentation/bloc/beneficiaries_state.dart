import 'package:equatable/equatable.dart';
import 'package:financeassignment/features/beneficiaries/domain/entities/beneficiary.dart';

sealed class BeneficiariesState extends Equatable {
  const BeneficiariesState();

  @override
  List<Object?> get props => [];
}

final class BeneficiariesLoading extends BeneficiariesState {
  const BeneficiariesLoading();
}

final class BeneficiariesLoaded extends BeneficiariesState {
  const BeneficiariesLoaded({
    required this.beneficiaries,
    this.updatingId = "",
    this.errorMessage = "",
    this.isFromCache = false,
  });
  final List<Beneficiary> beneficiaries;
  final String updatingId;
  final String errorMessage;
  final bool isFromCache;

  @override
  List<Object?> get props => [
    beneficiaries,
    updatingId,
    errorMessage,
    isFromCache,
  ];
}

final class BeneficiariesFailure extends BeneficiariesState {
  const BeneficiariesFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
