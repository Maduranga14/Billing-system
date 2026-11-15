import 'package:flutter/material.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/models/customer.dart';

class CustomerCreditCard extends StatelessWidget {
  final Customer customer;

  const CustomerCreditCard({super.key, required this.customer});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    final limit = customer.creditLimit;
    final balance = customer.balance;
    final available = customer.availableCredit;
    final hasCredit = limit > 0;
    final usedRatio = hasCredit ? (balance / limit).clamp(0.0, 1.0) : 0.0;

    Color progressColor;
    if (usedRatio >= 0.90 || balance > limit) {
      progressColor = colors.danger;
    } else if (usedRatio >= 0.70) {
      progressColor = colors.warning;
    } else {
      progressColor = colors.success;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Styled Trade Credit Card (Left 55%)
          Expanded(
            flex: 5,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colors.charcoalDark, colors.charcoalLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.credit_card, color: colors.primary, size: 22),
                          const SizedBox(width: 8),
                          const Text(
                            'COMMERCIAL TRADE ACCOUNT',
                            style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        customer.id.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white54,
                          fontFamily: 'monospace',
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Progress Bar & Percentage
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          hasCredit
                              ? 'Credit Line Used: ${(usedRatio * 100).toStringAsFixed(1)}%'
                              : 'No Credit Line Issued',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasCredit) ...[
                        const SizedBox(width: 8),
                        Text(
                          '\$${balance.toStringAsFixed(2)} / \$${limit.toStringAsFixed(2)}',
                          style: TextStyle(color: progressColor, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: hasCredit ? usedRatio : 0.0,
                      minHeight: 10,
                      backgroundColor: Colors.white24,
                      valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Metrics: Limit, Used, Available
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildMetricItem('Credit Limit', '\$${limit.toStringAsFixed(2)}', Colors.white),
                      _buildMetricItem('Available Credit', '\$${available.toStringAsFixed(2)}', colors.success),
                      _buildMetricItem('Loyalty Points', '${customer.loyaltyPoints} pts', colors.primary),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Outstanding Balance Card
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.cardBackground,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.account_balance_wallet_outlined, size: 18, color: colors.textSecondary),
                      const SizedBox(width: 6),
                      Text('Outstanding Balance', style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '\$${customer.balance.toStringAsFixed(2)}',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('Total unbilled & pending invoices', style: TextStyle(color: colors.textSecondary, fontSize: 11)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Overdue Amount Card (Red!)
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: customer.isOverdue ? colors.danger.withValues(alpha: 0.08) : colors.cardBackground,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: customer.isOverdue ? colors.danger.withValues(alpha: 0.5) : colors.borderLight,
                  width: customer.isOverdue ? 1.5 : 1.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        customer.isOverdue ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                        size: 18,
                        color: customer.isOverdue ? colors.danger : colors.success,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Overdue Amount',
                        style: TextStyle(
                          color: customer.isOverdue ? colors.danger : colors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '\$${customer.overdueAmount.toStringAsFixed(2)}',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: customer.isOverdue ? colors.danger : colors.success,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    customer.isOverdue ? 'Action required (>30 days)' : 'All invoices up to date',
                    style: TextStyle(
                      color: customer.isOverdue ? colors.danger : colors.textSecondary,
                      fontSize: 11,
                      fontWeight: customer.isOverdue ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem(String label, String value, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(color: valueColor, fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}
