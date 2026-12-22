import 'package:financeassignment/core/errors/app_exception.dart';
import 'package:financeassignment/features/beneficiaries/domain/repositories/beneficiaries_repository.dart';
import 'package:financeassignment/features/beneficiaries/domain/usecases/beneficiary_rules.dart';
import 'package:financeassignment/features/beneficiaries/presentation/bloc/add_beneficiary_event.dart';
import 'package:financeassignment/features/beneficiaries/presentation/bloc/add_beneficiary_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddBeneficiaryBloc
    extends Bloc<AddBeneficiarySubmitted, AddBeneficiaryState> {
  AddBeneficiaryBloc({required this._repository})
    : super(const AddBeneficiaryState()) {
    on<AddBeneficiarySubmitted>(_onSubmitted);
  }

  final BeneficiariesRepository _repository;

  Future<void> _onSubmitted(
    AddBeneficiarySubmitted event,
    Emitter<AddBeneficiaryState> emit,
  ) async {
    if (state.status == AddBeneficiaryStatus.saving) return;

    final isNicknameValid = BeneficiaryRules.isNicknameValid(event.nickname);
    final phoneNumber = BeneficiaryRules.normalizePhoneNumber(
      event.phoneNumber,
    );
    if (!isNicknameValid || phoneNumber == null) {
      emit(
        AddBeneficiaryState(
          isNicknameInvalid: !isNicknameValid,
          isPhoneInvalid: phoneNumber == null,
        ),
      );
      return;
    }

    emit(const AddBeneficiaryState(status: AddBeneficiaryStatus.saving));
    try {
      await _repository.addBeneficiary(
        nickname: event.nickname.trim(),
        phoneNumber: phoneNumber,
      );
      emit(const AddBeneficiaryState(status: AddBeneficiaryStatus.success));
    } on AppException catch (error) {
      emit(
        AddBeneficiaryState(
          status: AddBeneficiaryStatus.failure,
          errorMessage: error is RejectedException
              ? error.message
              : 'We couldn’t save this beneficiary. Please try again.',
        ),
      );
    }
  }
}
