import 'package:financeassignment/core/errors/app_exception.dart';
import 'package:financeassignment/features/beneficiaries/domain/repositories/beneficiaries_repository.dart';
import 'package:financeassignment/features/beneficiaries/presentation/bloc/beneficiaries_event.dart';
import 'package:financeassignment/features/beneficiaries/presentation/bloc/beneficiaries_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BeneficiariesBloc extends Bloc<BeneficiariesEvent, BeneficiariesState> {
  BeneficiariesBloc({required this._repository})
    : super(const BeneficiariesLoading()) {
    on<BeneficiariesLoadRequested>(_onLoadRequested);
    on<BeneficiaryActiveChanged>(_onActiveChanged);
  }

  final BeneficiariesRepository _repository;

  Future<void> _onLoadRequested(
    BeneficiariesLoadRequested event,
    Emitter<BeneficiariesState> emit,
  ) async {
    if (state is! BeneficiariesLoaded) emit(const BeneficiariesLoading());
    try {
      final result = await _repository.getBeneficiaries();
      emit(
        BeneficiariesLoaded(
          beneficiaries: result.data,
          isFromCache: result.isFromCache,
        ),
      );
    } on Exception {
      emit(
        const BeneficiariesFailure(
          message: 'We couldn’t load your beneficiaries. Please try again.',
        ),
      );
    }
  }

  Future<void> _onActiveChanged(
    BeneficiaryActiveChanged event,
    Emitter<BeneficiariesState> emit,
  ) async {
    final current = state;
    if (current is! BeneficiariesLoaded || current.updatingId != "") return;

    emit(
      BeneficiariesLoaded(
        beneficiaries: current.beneficiaries,
        updatingId: event.id,
      ),
    );

    try {
      final updated = await _repository.setBeneficiaryActive(
        id: event.id,
        isActive: event.isActive,
      );
      emit(
        BeneficiariesLoaded(
          beneficiaries: [
            for (final beneficiary in current.beneficiaries)
              if (beneficiary.id == updated.id) updated else beneficiary,
          ],
        ),
      );
    } on RejectedException catch (error) {
      emit(
        BeneficiariesLoaded(
          beneficiaries: current.beneficiaries,
          errorMessage: error.message,
        ),
      );
    } on Exception {
      emit(
        BeneficiariesLoaded(
          beneficiaries: current.beneficiaries,
          errorMessage: 'We couldn’t save the change. Please try again.',
        ),
      );
    }
  }
}
