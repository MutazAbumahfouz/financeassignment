import 'package:financeassignment/core/errors/app_exception.dart';
import 'package:financeassignment/features/account/domain/entities/user.dart';
import 'package:financeassignment/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:financeassignment/features/top_up/domain/repositories/top_up_repository.dart';
import 'package:financeassignment/features/top_up/domain/usecases/check_top_up.dart';
import 'package:financeassignment/features/top_up/presentation/bloc/top_up_event.dart';
import 'package:financeassignment/features/top_up/presentation/bloc/top_up_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class TopUpBloc extends Bloc<TopUpEvent, TopUpState> {
  TopUpBloc({
    required this._repository,
    required this._user,
    required this._beneficiary,
    required this._totalUsedInFils,
  }) : super(const TopUpState()) {
    on<TopUpAmountSelected>(_onAmountSelected);
    on<TopUpSubmitted>(_onSubmitted);
  }

  final TopUpRepository _repository;
  final User _user;
  final Beneficiary _beneficiary;
  final int _totalUsedInFils;

  static const _checkTopUp = CheckTopUp();
  String _idempotencyKey = '';

  void _onAmountSelected(TopUpAmountSelected event, Emitter<TopUpState> emit) {
    final isLocked =
        state.status == TopUpStatus.submitting ||
        state.status == TopUpStatus.success;
    if (isLocked || event.amountInFils == state.amountInFils) return;

    // New amount = new key. Trying again keeps the same key.
    _idempotencyKey = const Uuid().v4();
    emit(
      TopUpState(
        amountInFils: event.amountInFils,
        rejection: _checkTopUp(
          amountInFils: event.amountInFils,
          user: _user,
          beneficiaryUsedInFils: _beneficiary.toppedUpAmountByFils,
          totalUsedInFils: _totalUsedInFils,
        ),
      ),
    );
  }

  Future<void> _onSubmitted(
    TopUpSubmitted event,
    Emitter<TopUpState> emit,
  ) async {
    final amountInFils = state.amountInFils;
    if (amountInFils == null || !state.canSubmit) return;

    emit(state.withStatus(TopUpStatus.submitting));
    try {
      await _repository.topUp(
        beneficiaryId: _beneficiary.id,
        amountInFils: amountInFils,
        idempotencyKey: _idempotencyKey,
      );
      emit(state.withStatus(TopUpStatus.success));
    } on AppException catch (error) {
      emit(
        state.withStatus(TopUpStatus.failure, errorMessage: _messageFor(error)),
      );
    }
  }

  String _messageFor(AppException error) => switch (error) {
    OfflineException() => 'You’re offline. Connect and try again.',
    NoResponseException() =>
      'We’re not sure this went through. Try again: you won’t be charged twice.',
    ServerException() =>
      'Something went wrong on our side. Try again: you won’t be charged twice.',
    RejectedException(:final message) => message,
  };
}
