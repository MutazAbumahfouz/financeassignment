import 'package:equatable/equatable.dart';

sealed class AccountEvent extends Equatable {
  const AccountEvent();

  @override
  List<Object?> get props => [];
}

final class AccountLoadRequested extends AccountEvent {
  const AccountLoadRequested();
}
