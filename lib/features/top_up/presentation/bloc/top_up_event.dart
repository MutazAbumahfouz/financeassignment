import 'package:equatable/equatable.dart';

sealed class TopUpEvent extends Equatable {
  const TopUpEvent();

  @override
  List<Object?> get props => [];
}

final class TopUpAmountSelected extends TopUpEvent {
  const TopUpAmountSelected(this.amountInFils);

  final int amountInFils;

  @override
  List<Object?> get props => [amountInFils];
}

final class TopUpSubmitted extends TopUpEvent {
  const TopUpSubmitted();
}
