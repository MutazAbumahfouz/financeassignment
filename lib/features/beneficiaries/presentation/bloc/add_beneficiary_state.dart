import 'package:equatable/equatable.dart';

enum AddBeneficiaryStatus { editing, saving, success, failure }

final class AddBeneficiaryState extends Equatable {
  const AddBeneficiaryState({
    this.status = AddBeneficiaryStatus.editing,
    this.isNicknameInvalid = false,
    this.isPhoneInvalid = false,
    this.errorMessage = '',
  });

  final AddBeneficiaryStatus status;
  final bool isNicknameInvalid;
  final bool isPhoneInvalid;
  final String errorMessage;

  @override
  List<Object?> get props => [
    status,
    isNicknameInvalid,
    isPhoneInvalid,
    errorMessage,
  ];
}
