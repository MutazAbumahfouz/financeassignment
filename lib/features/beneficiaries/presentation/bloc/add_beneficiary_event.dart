import 'package:equatable/equatable.dart';

final class AddBeneficiarySubmitted extends Equatable {
  const AddBeneficiarySubmitted({
    required this.nickname,
    required this.phoneNumber,
  });

  final String nickname;
  final String phoneNumber;

  @override
  List<Object?> get props => [nickname, phoneNumber];
}
