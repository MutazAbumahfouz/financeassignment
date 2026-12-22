import 'package:financeassignment/core/utils/digits_formatter.dart';
import 'package:financeassignment/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:financeassignment/features/beneficiaries/domain/usecases/beneficiary_rules.dart';
import 'package:financeassignment/features/top_up/domain/entities/top_up_limits.dart';
import 'package:flutter/material.dart';

/// Shows how much of the monthly total is used, and how many are active.
class MonthlySummary extends StatelessWidget {
  const MonthlySummary({super.key, required this.beneficiaries});

  final List<Beneficiary> beneficiaries;

  @override
  Widget build(BuildContext context) {
    final activeCount = beneficiaries.where((item) => item.isActive).length;
    final totalUsed = beneficiaries.fold(
      0,
      (total, item) => total + item.toppedUpAmountByFils,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${formatFils(totalUsed)} of '
              '${formatFils(TopUpLimits.totalPerMonthInFils)} this month',
            ),
          ),
          Text('$activeCount of ${BeneficiaryRules.maxActive} active'),
        ],
      ),
    );
  }
}
