import 'package:financeassignment/features/account/domain/repositories/account_repository.dart';
import 'package:financeassignment/features/account/presentation/bloc/account_event.dart';
import 'package:financeassignment/features/account/presentation/bloc/account_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AccountBloc extends Bloc<AccountEvent, AccountState> {
  AccountBloc({required this._repository}) : super(const AccountLoading()) {
    on<AccountLoadRequested>(_onLoadRequested);
  }

  final AccountRepository _repository;

  Future<void> _onLoadRequested(
    AccountLoadRequested event,
    Emitter<AccountState> emit,
  ) async {
    if (state is! AccountLoaded) emit(const AccountLoading());
    try {
      final result = await _repository.getUser();
      emit(AccountLoaded(user: result.data, isFromCache: result.isFromCache));
    } on Exception {
      emit(const AccountFailure());
    }
  }
}
