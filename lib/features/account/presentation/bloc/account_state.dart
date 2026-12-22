import 'package:equatable/equatable.dart';
import 'package:financeassignment/features/account/domain/entities/user.dart';

sealed class AccountState extends Equatable {
  const AccountState();

  @override
  List<Object?> get props => [];
}

final class AccountLoading extends AccountState {
  const AccountLoading();
}

final class AccountLoaded extends AccountState {
  const AccountLoaded({required this.user, this.isFromCache = false});

  final User user;
  final bool isFromCache;

  @override
  List<Object?> get props => [user, isFromCache];
}

final class AccountFailure extends AccountState {
  const AccountFailure();
}
