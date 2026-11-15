import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/features/reports/models/dashboard_data.dart';
import 'package:pos_system/features/reports/providers/dashboard_providers.dart';
import 'package:pos_system/shared/widgets/app_card.dart';

class RecentTransactionsTable extends ConsumerWidget {
  const RecentTransactionsTable({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final transactions = ref.watch(recentTransactionsProvider);

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.receipt_long_outlined, color: colors.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Recent Transactions',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
              Text(
                'Live Terminal Stream',
                style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Scrollable Data Table or Empty State
          if (transactions.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 36),
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.receipt_outlined, size: 48, color: colors.textSecondary.withValues(alpha: 0.5)),
                  const SizedBox(height: 12),
                  Text('No Transactions in Selected Period', style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text('Completed sales and register refunds will appear in this log.', style: TextStyle(color: colors.textSecondary, fontSize: 13)),
                ],
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colors.borderLight),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(colors.inputBackground),
                    headingRowHeight: 46,
                    dataRowMinHeight: 52,
                    dataRowMaxHeight: 56,
                    columnSpacing: 24,
                    horizontalMargin: 16,
                    columns: const [
                      DataColumn(label: Text('Time', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Receipt No.', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Customer', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Items', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Total', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
                      DataColumn(label: Text('Payment Method', style: TextStyle(fontWeight: FontWeight.bold))),
                    ],
                    rows: [
                      for (int i = 0; i < transactions.length; i++)
                        _buildRow(context, transactions[i], isEven: i.isEven),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  DataRow _buildRow(BuildContext context, DashboardTransactionItem tx, {required bool isEven}) {
    final colors = context.appColors;

    Color methodColor;
    IconData methodIcon;
    switch (tx.paymentMethod) {
      case 'On Account':
        methodColor = colors.warning;
        methodIcon = Icons.account_balance_outlined;
        break;
      case 'Card':
        methodColor = const Color(0xFF1E88E5);
        methodIcon = Icons.credit_card;
        break;
      case 'PayNow QR':
        methodColor = const Color(0xFF8E24AA);
        methodIcon = Icons.qr_code;
        break;
      case 'Bank Transfer':
        methodColor = const Color(0xFF00897B);
        methodIcon = Icons.account_balance_wallet_outlined;
        break;
      case 'Cash':
      default:
        methodColor = colors.success;
        methodIcon = Icons.payments_outlined;
        break;
    }

    return DataRow(
      color: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.hovered)) {
          return colors.primary.withValues(alpha: 0.05);
        }
        return isEven ? colors.cardBackground : colors.inputBackground.withValues(alpha: 0.4);
      }),
      cells: [
        // Time
        DataCell(
          Text(
            tx.time,
            style: TextStyle(color: colors.textSecondary, fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ),

        // Receipt No.
        DataCell(
          Text(
            tx.receiptNo,
            style: const TextStyle(fontWeight: FontWeight.w600, fontFamily: 'monospace', fontSize: 12),
          ),
        ),

        // Customer
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tx.customerName,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  color: colors.textPrimary,
                ),
              ),
              if (tx.isContractor) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Trade',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: colors.primary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

        // Items
        DataCell(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              '${tx.itemCount} items: ${tx.itemsSummary}',
              style: TextStyle(color: colors.textSecondary, fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),

        // Total
        DataCell(
          Text(
            '\$${tx.total.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: colors.textPrimary,
            ),
          ),
        ),

        // Payment Method Badge
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: methodColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: methodColor.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(methodIcon, size: 14, color: methodColor),
                const SizedBox(width: 4),
                Text(
                  tx.paymentMethod,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: methodColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
