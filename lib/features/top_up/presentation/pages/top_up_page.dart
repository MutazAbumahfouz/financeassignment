import 'package:financeassignment/core/utils/digits_formatter.dart';
import 'package:financeassignment/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:financeassignment/features/top_up/presentation/bloc/top_up_bloc.dart';
import 'package:financeassignment/features/top_up/presentation/bloc/top_up_state.dart';
import 'package:financeassignment/features/top_up/presentation/widgets/top_up_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TopUpPage extends StatelessWidget {
  const TopUpPage({
    super.key,
    required this.beneficiary,
    required this.balanceInFils,
  });

  final Beneficiary beneficiary;
  final int balanceInFils;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TopUpBloc, TopUpState>(
      builder: (context, state) => PopScope(
        canPop: state.status != TopUpStatus.submitting,
        child: Scaffold(
          appBar: AppBar(title: Text('Top up ${beneficiary.nickname}')),
          body: state.status == TopUpStatus.success
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 72,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${formatFils(state.amountInFils ?? 0)} sent to '
                        '${beneficiary.nickname}',
                        style: Theme.of(context).textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Done'),
                      ),
                    ],
                  ),
                )
              : TopUpForm(
                  state: state,
                  phoneNumber: beneficiary.phoneNumber,
                  balanceInFils: balanceInFils,
                ),
        ),
      ),
    );
  }
}
