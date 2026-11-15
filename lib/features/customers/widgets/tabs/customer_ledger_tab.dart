import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/models/customer.dart';
import 'package:pos_system/features/customers/providers/customers_providers.dart';

class CustomerLedgerTab extends ConsumerWidget {
  final Customer customer;

  const CustomerLedgerTab({super.key, required this.customer});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final ledger = ref.watch(customerLedgerProvider(customer.id));

    if (ledger.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.account_balance_wallet_outlined, size: 48, color: colors.textSecondary.withValues(alpha: 0.5)),
              const SizedBox(height: 12),
              Text('No Ledger Entries', style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary, fontSize: 16)),
              const SizedBox(height: 4),
              Text('Debits, credits, and balance adjustments will appear here.', style: TextStyle(color: colors.textSecondary, fontSize: 13)),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: colors.cardBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colors.borderLight),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
          headingRowColor: WidgetStateProperty.all(colors.inputBackground),
          headingRowHeight: 46,
          dataRowMinHeight: 52,
          dataRowMaxHeight: 56,
          columnSpacing: 20,
          horizontalMargin: 16,
          columns: const [
            DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Reference', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Type', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Debit (+)', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
            DataColumn(label: Text('Credit (-)', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
            DataColumn(label: Text('Running Balance', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
          ],
          rows: ledger.map((entry) {
            return DataRow(
              cells: [
                DataCell(Text(entry.date)),
                DataCell(Text(entry.reference, style: const TextStyle(fontWeight: FontWeight.w600, fontFamily: 'monospace'))),
                DataCell(Text(entry.type)),
                DataCell(
                  Text(
                    entry.debit > 0 ? '+\$${entry.debit.toStringAsFixed(2)}' : '-',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: entry.debit > 0 ? colors.textPrimary : colors.textSecondary,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    entry.credit > 0 ? '-\$${entry.credit.toStringAsFixed(2)}' : '-',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: entry.credit > 0 ? colors.success : colors.textSecondary,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    '\$${entry.balance.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
        ),
      ),
    );
  }
}
