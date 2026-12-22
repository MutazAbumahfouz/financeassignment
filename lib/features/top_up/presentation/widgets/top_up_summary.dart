import 'package:financeassignment/core/utils/digits_formatter.dart';
import 'package:financeassignment/features/top_up/domain/entities/top_up_limits.dart';
import 'package:flutter/material.dart';

/// Shows the amount, the fee and what the user will pay in total.
class TopUpSummary extends StatelessWidget {
  const TopUpSummary({super.key, required this.amountInFils});

  final int amountInFils;

  @override
  Widget build(BuildContext context) {
    final total = amountInFils + TopUpLimits.feeInFils;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _SummaryRow(label: 'Top-up', value: formatFils(amountInFils)),
            const SizedBox(height: 8),
            _SummaryRow(label: 'Fee', value: formatFils(TopUpLimits.feeInFils)),
            const Divider(height: 24),
            _SummaryRow(
              label: 'You pay',
              value: formatFils(total),
              isBold: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  final String label;
  final String value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final style = isBold ? Theme.of(context).textTheme.titleMedium : null;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}
