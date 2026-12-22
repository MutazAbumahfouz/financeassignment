import 'package:equatable/equatable.dart';

sealed class BeneficiariesEvent extends Equatable {
  const BeneficiariesEvent();

  @override
  List<Object?> get props => [];
}

final class BeneficiariesLoadRequested extends BeneficiariesEvent {
  const BeneficiariesLoadRequested();
}

final class BeneficiaryActiveChanged extends BeneficiariesEvent {
  const BeneficiaryActiveChanged({required this.id, required this.isActive});

  final String id;
  final bool isActive;

  @override
  List<Object?> get props => [id, isActive];
}
