import 'package:financeassignment/core/utils/digits_formatter.dart';
import 'package:financeassignment/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:flutter/material.dart';

class BeneficiaryCard extends StatelessWidget {
  const BeneficiaryCard({
    super.key,
    required this.beneficiary,
    required this.monthlyLimitInFils,
    required this.isUpdating,
    required this.onToggleActive,
    required this.onTopUp,
  });

  final Beneficiary beneficiary;

  /// Null until we know whether the user is verified.
  final int? monthlyLimitInFils;
  final bool isUpdating;
  final VoidCallback? onToggleActive;
  final VoidCallback? onTopUp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final used = beneficiary.toppedUpAmountByFils;
    final limit = monthlyLimitInFils;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  child: Text(beneficiary.nickname.characters.first),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        beneficiary.nickname,
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(formatPhoneNumber(beneficiary.phoneNumber)),
                    ],
                  ),
                ),
                if (!beneficiary.isActive)
                  Text('Inactive', style: theme.textTheme.labelLarge),
              ],
            ),
            const SizedBox(height: 16),
            if (limit != null) ...[
              LinearProgressIndicator(value: used / limit),
              const SizedBox(height: 8),
            ],
            Text(
              limit == null
                  ? '${formatFils(used)} used this month'
                  : '${formatFils(used)} of ${formatFils(limit)} this month',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: onToggleActive,
                  child: Text(
                    isUpdating
                        ? 'Saving…'
                        : beneficiary.isActive
                        ? 'Deactivate'
                        : 'Activate',
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: onTopUp, child: const Text('Top up')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
