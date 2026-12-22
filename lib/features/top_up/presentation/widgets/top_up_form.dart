import 'package:financeassignment/core/utils/digits_formatter.dart';
import 'package:financeassignment/features/top_up/domain/entities/top_up_limits.dart';
import 'package:financeassignment/features/top_up/domain/usecases/check_top_up.dart';
import 'package:financeassignment/features/top_up/presentation/bloc/top_up_bloc.dart';
import 'package:financeassignment/features/top_up/presentation/bloc/top_up_event.dart';
import 'package:financeassignment/features/top_up/presentation/bloc/top_up_state.dart';
import 'package:financeassignment/features/top_up/presentation/widgets/top_up_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TopUpForm extends StatelessWidget {
  const TopUpForm({
    super.key,
    required this.state,
    required this.phoneNumber,
    required this.balanceInFils,
  });

  final TopUpState state;
  final String phoneNumber;
  final int balanceInFils;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TopUpBloc>();
    final amount = state.amountInFils;
    final isSubmitting = state.status == TopUpStatus.submitting;
    final error = _rejectionMessage(state.rejection) ?? state.errorMessage;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(formatPhoneNumber(phoneNumber)),
        Text('Balance: ${formatFils(balanceInFils)}'),
        const SizedBox(height: 24),
        Text(
          'Choose an amount',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in TopUpLimits.optionsInFils)
              ChoiceChip(
                label: Text(formatFils(option)),
                selected: option == amount,
                showCheckmark: false,
                onSelected: isSubmitting
                    ? null
                    : (_) => bloc.add(TopUpAmountSelected(option)),
              ),
          ],
        ),
        const SizedBox(height: 24),
        if (amount != null) ...[
          TopUpSummary(amountInFils: amount),
          const SizedBox(height: 16),
        ],
        if (error.isNotEmpty) ...[
          Text(
            error,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: 16),
        ],
        FilledButton(
          onPressed: state.canSubmit
              ? () => bloc.add(const TopUpSubmitted())
              : null,
          child: Text(switch (state.status) {
            TopUpStatus.submitting => 'Sending…',
            TopUpStatus.failure => 'Try again',
            _ => 'Confirm top-up',
          }),
        ),
      ],
    );
  }

  String? _rejectionMessage(TopUpRejection? rejection) => switch (rejection) {
    null => null,
    TopUpRejection.totalLimitReached =>
      'This is over your monthly total of '
          '${formatFils(TopUpLimits.totalPerMonthInFils)}.',
    TopUpRejection.beneficiaryLimitReached =>
      'This is over the monthly limit for this beneficiary.',
    TopUpRejection.insufficientBalance =>
      'Your balance doesn’t cover this amount and the fee.',
  };
}
