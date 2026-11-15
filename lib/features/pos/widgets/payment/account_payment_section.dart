import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../models/customer.dart';

class AccountPaymentSection extends StatelessWidget {
  final Customer customer;
  final double requiredAmount;

  const AccountPaymentSection({
    super.key,
    required this.customer,
    required this.requiredAmount,
  });

  bool get isWalkIn => !customer.isContractor;
  bool get exceedsLimit => isWalkIn || (requiredAmount > customer.availableCredit);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    final newBalance = customer.balance + requiredAmount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Customer Header Tile
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surfaceVariant,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.cardBorder),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: colors.charcoal,
                child: Icon(
                  customer.isContractor ? Icons.business : Icons.person_outline,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      customer.isContractor
                          ? '${customer.company.isNotEmpty ? customer.company : "Contractor Account"} • ${customer.priceTier.label} Tier'
                          : 'Walk-in Customer (No Credit Account)',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.subtext,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Credit Stats Grid
        Row(
          children: [
            Expanded(
              child: _creditCard(
                context,
                'Credit Limit',
                Formatters.currency(customer.creditLimit),
                Icons.account_balance,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _creditCard(
                context,
                'Current Balance',
                Formatters.currency(customer.balance),
                Icons.receipt_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _creditCard(
                context,
                'Available Credit',
                Formatters.currency(customer.availableCredit),
                Icons.check_circle_outline,
                isHighlight: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Red Warning Banner or Approved Info
        if (isWalkIn)
          _buildWarningBanner(
            context,
            title: 'No Credit Facility',
            message:
                'Walk-in customer has no credit facility. Please select a registered contractor (press F4) or choose another payment method.',
          )
        else if (exceedsLimit)
          _buildWarningBanner(
            context,
            title: 'Credit Limit Exceeded',
            message:
                'Charging ${Formatters.currency(requiredAmount)} exceeds available credit (${Formatters.currency(customer.availableCredit)}) by ${Formatters.currency(requiredAmount - customer.availableCredit)}. Please settle balance or use another method.',
          )
        else
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colors.success, width: 1.5),
            ),
            child: Row(
              children: [
                Icon(Icons.verified, color: colors.success, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Credit Facility Approved',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.success,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Amount ${Formatters.currency(requiredAmount)} will be charged to account. Updated balance: ${Formatters.currency(newBalance)}.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _creditCard(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    bool isHighlight = false,
  }) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isHighlight
            ? colors.safetyOrange.withValues(alpha: 0.08)
            : colors.surfaceVariant,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isHighlight ? colors.safetyOrange : colors.cardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: isHighlight ? colors.safetyOrange : colors.subtext,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.subtext,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: isHighlight ? colors.safetyOrange : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningBanner(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.danger.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.danger, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: colors.danger, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.danger,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
