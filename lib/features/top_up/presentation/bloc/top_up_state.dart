import 'package:equatable/equatable.dart';
import 'package:financeassignment/features/top_up/domain/usecases/check_top_up.dart';

enum TopUpStatus { editing, submitting, success, failure }

final class TopUpState extends Equatable {
  const TopUpState({
    this.amountInFils,
    this.rejection,
    this.status = TopUpStatus.editing,
    this.errorMessage = '',
  });

  final int? amountInFils;
  final TopUpRejection? rejection;
  final TopUpStatus status;
  final String errorMessage;

  bool get canSubmit =>
      amountInFils != null &&
      rejection == null &&
      status != TopUpStatus.submitting &&
      status != TopUpStatus.success;

  TopUpState withStatus(TopUpStatus status, {String errorMessage = ''}) {
    return TopUpState(
      amountInFils: amountInFils,
      rejection: rejection,
      status: status,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [amountInFils, rejection, status, errorMessage];
}
