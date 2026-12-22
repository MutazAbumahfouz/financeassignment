import 'package:financeassignment/features/account/presentation/bloc/account_bloc.dart';
import 'package:financeassignment/features/account/presentation/bloc/account_event.dart';
import 'package:financeassignment/features/account/presentation/bloc/account_state.dart';
import 'package:financeassignment/features/account/presentation/widgets/account_header.dart';
import 'package:financeassignment/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:financeassignment/features/beneficiaries/domain/repositories/beneficiaries_repository.dart';
import 'package:financeassignment/features/beneficiaries/domain/usecases/beneficiary_rules.dart';
import 'package:financeassignment/features/beneficiaries/presentation/bloc/add_beneficiary_bloc.dart';
import 'package:financeassignment/features/beneficiaries/presentation/bloc/beneficiaries_bloc.dart';
import 'package:financeassignment/features/beneficiaries/presentation/bloc/beneficiaries_event.dart';
import 'package:financeassignment/features/beneficiaries/presentation/bloc/beneficiaries_state.dart';
import 'package:financeassignment/features/beneficiaries/presentation/pages/add_beneficiary_page.dart';
import 'package:financeassignment/features/beneficiaries/presentation/widgets/beneficiary_card.dart';
import 'package:financeassignment/features/top_up/domain/repositories/top_up_repository.dart';
import 'package:financeassignment/features/top_up/presentation/bloc/top_up_bloc.dart';
import 'package:financeassignment/features/top_up/presentation/pages/top_up_page.dart';
import 'package:financeassignment/features/beneficiaries/presentation/widgets/saved_data_banner.dart';
import 'package:financeassignment/features/beneficiaries/presentation/widgets/monthly_summary.dart';
import 'package:financeassignment/features/top_up/domain/entities/top_up_limits.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BeneficiariesPage extends StatelessWidget {
  const BeneficiariesPage({super.key});

  Future<void> _openAddBeneficiary(BuildContext context) async {
    final beneficiariesBloc = context.read<BeneficiariesBloc>();
    final repository = context.read<BeneficiariesRepository>();

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => AddBeneficiaryBloc(repository: repository),
          child: const AddBeneficiaryPage(),
        ),
      ),
    );

    beneficiariesBloc.add(const BeneficiariesLoadRequested());
  }

  Future<void> _openTopUp(
    BuildContext context,
    Beneficiary beneficiary,
    List<Beneficiary> beneficiaries,
  ) async {
    final accountBloc = context.read<AccountBloc>();
    final beneficiariesBloc = context.read<BeneficiariesBloc>();
    final repository = context.read<TopUpRepository>();
    final accountState = accountBloc.state;
    if (accountState is! AccountLoaded) return;

    final totalUsedInFils = beneficiaries.fold(
      0,
      (total, item) => total + item.toppedUpAmountByFils,
    );

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => TopUpBloc(
            repository: repository,
            user: accountState.user,
            beneficiary: beneficiary,
            totalUsedInFils: totalUsedInFils,
          ),
          child: TopUpPage(
            beneficiary: beneficiary,
            balanceInFils: accountState.user.balanceInFils,
          ),
        ),
      ),
    );

    accountBloc.add(const AccountLoadRequested());
    beneficiariesBloc.add(const BeneficiariesLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;

    final monthlyLimitInFils = context.select<AccountBloc, int?>(
      (bloc) => switch (bloc.state) {
        AccountLoaded(:final user) => TopUpLimits.perBeneficiaryInFils(
          isVerified: user.isVerified,
        ),
        _ => null,
      },
    );

    // White icons
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        bottomNavigationBar: BlocBuilder<BeneficiariesBloc, BeneficiariesState>(
          builder: (context, state) {
            if (state is! BeneficiariesLoaded) return const SizedBox.shrink();

            final activeCount = state.beneficiaries
                .where((item) => item.isActive)
                .length;
            final isFull = activeCount >= BeneficiaryRules.maxActive;

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: isFull || state.isFromCache
                      ? null
                      : () => _openAddBeneficiary(context),
                  child: Text(
                    isFull
                        ? 'Maximum of ${BeneficiaryRules.maxActive} active reached'
                        : 'Add beneficiary',
                  ),
                ),
              ),
            );
          },
        ),
        body: Column(
          children: [
            Container(color: color, height: MediaQuery.of(context).padding.top),
            const AccountHeader(),
            BlocBuilder<BeneficiariesBloc, BeneficiariesState>(
              builder: (context, state) {
                if (state is! BeneficiariesLoaded || !state.isFromCache) {
                  return const SizedBox.shrink();
                }
                return SavedDataBanner(
                  onRetry: () {
                    context.read<AccountBloc>().add(
                      const AccountLoadRequested(),
                    );
                    context.read<BeneficiariesBloc>().add(
                      const BeneficiariesLoadRequested(),
                    );
                  },
                );
              },
            ),
            BlocBuilder<BeneficiariesBloc, BeneficiariesState>(
              builder: (context, state) => state is BeneficiariesLoaded
                  ? MonthlySummary(beneficiaries: state.beneficiaries)
                  : const SizedBox.shrink(),
            ),
            Expanded(
              child: BlocConsumer<BeneficiariesBloc, BeneficiariesState>(
                listener: (context, state) {
                  if (state is BeneficiariesLoaded &&
                      state.errorMessage.isNotEmpty) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(state.errorMessage)));
                  }
                },
                builder: (context, state) => switch (state) {
                  BeneficiariesLoading() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  BeneficiariesLoaded(beneficiaries: []) => const Center(
                    child: Text('Add a UAE number to send your first top-up.'),
                  ),
                  BeneficiariesLoaded() => ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.beneficiaries.length,
                    itemBuilder: (context, index) {
                      final beneficiary = state.beneficiaries[index];

                      return BeneficiaryCard(
                        beneficiary: beneficiary,
                        monthlyLimitInFils: monthlyLimitInFils,
                        isUpdating: state.updatingId == beneficiary.id,
                        onToggleActive:
                            state.updatingId.isNotEmpty || state.isFromCache
                            ? null
                            : () => context.read<BeneficiariesBloc>().add(
                                BeneficiaryActiveChanged(
                                  id: beneficiary.id,
                                  isActive: !beneficiary.isActive,
                                ),
                              ),
                        onTopUp:
                            beneficiary.isActive &&
                                state.updatingId.isEmpty &&
                                !state.isFromCache &&
                                monthlyLimitInFils != null
                            ? () => _openTopUp(
                                context,
                                beneficiary,
                                state.beneficiaries,
                              )
                            : null,
                      );
                    },
                  ),
                  BeneficiariesFailure() => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(state.message),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => context
                              .read<BeneficiariesBloc>()
                              .add(const BeneficiariesLoadRequested()),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
