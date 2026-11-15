import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/models/customer.dart';
import 'package:pos_system/features/customers/providers/customers_providers.dart';

class CustomerPaymentsTab extends ConsumerWidget {
  final Customer customer;

  const CustomerPaymentsTab({super.key, required this.customer});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final payments = ref.watch(customerPaymentsProvider(customer.id));

    if (payments.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.payments_outlined, size: 48, color: colors.textSecondary.withValues(alpha: 0.5)),
              const SizedBox(height: 12),
              Text('No Payments Recorded', style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary, fontSize: 16)),
              const SizedBox(height: 4),
              Text('Settlements and received payments on account will appear here.', style: TextStyle(color: colors.textSecondary, fontSize: 13)),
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
            DataColumn(label: Text('Receipt #', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Payment Method', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Amount Paid', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
            DataColumn(label: Text('Cashier / Staff', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Reference / Notes', style: TextStyle(fontWeight: FontWeight.bold))),
          ],
          rows: payments.map((p) {
            return DataRow(
              cells: [
                DataCell(Text(p.receiptNo, style: const TextStyle(fontWeight: FontWeight.w600, fontFamily: 'monospace'))),
                DataCell(Text(p.date)),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_outline, size: 16, color: colors.success),
                      const SizedBox(width: 6),
                      Text(p.method),
                    ],
                  ),
                ),
                DataCell(
                  Text(
                    '\$${p.amount.toStringAsFixed(2)}',
                    style: TextStyle(fontWeight: FontWeight.bold, color: colors.success),
                  ),
                ),
                DataCell(Text(p.receivedBy)),
                DataCell(Text(p.notes, style: TextStyle(color: colors.textSecondary))),
              ],
            );
          }).toList(),
        ),
        ),
      ),
    );
  }
}
