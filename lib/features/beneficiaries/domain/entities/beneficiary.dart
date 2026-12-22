import 'package:equatable/equatable.dart';

class Beneficiary extends Equatable {
  const Beneficiary({
    required this.id,
    required this.nickname,
    required this.phoneNumber,
    required this.isActive,
    required this.toppedUpAmountByFils,
  });

  final String id;
  final String nickname;
  final String phoneNumber;
  final bool isActive;
  final int toppedUpAmountByFils;

  @override
  List<Object?> get props => [
    id,
    nickname,
    phoneNumber,
    isActive,
    toppedUpAmountByFils,
  ];
}
