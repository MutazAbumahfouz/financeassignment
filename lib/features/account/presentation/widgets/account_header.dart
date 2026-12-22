import 'package:financeassignment/core/utils/digits_formatter.dart';
import 'package:financeassignment/features/account/presentation/bloc/account_bloc.dart';
import 'package:financeassignment/features/account/presentation/bloc/account_event.dart';
import 'package:financeassignment/features/account/presentation/bloc/account_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AccountHeader extends StatelessWidget {
  const AccountHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      color: theme.colorScheme.primary,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: color),
        child: BlocBuilder<AccountBloc, AccountState>(
          builder: (context, state) => switch (state) {
            AccountLoading() => const Text('Loading balance…'),
            AccountLoaded(:final user, :final isFromCache) => Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isFromCache ? 'Last saved balance' : 'Balance'),
                      Text(
                        formatFils(user.balanceInFils),
                        style: theme.textTheme.headlineLarge?.copyWith(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 30,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  user.isVerified ? Icons.verified : Icons.info_outline,
                  color: color,
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(user.isVerified ? 'Verified' : 'Not verified'),
              ],
            ),
            AccountFailure() => TextButton(
              style: TextButton.styleFrom(foregroundColor: color),
              onPressed: () =>
                  context.read<AccountBloc>().add(const AccountLoadRequested()),
              child: const Text('Couldn’t load your balance. Try again'),
            ),
          },
        ),
      ),
    );
  }
}
