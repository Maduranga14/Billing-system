import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/models/customer.dart';
import 'package:pos_system/features/customers/providers/customers_providers.dart';

class CustomerPurchasesTab extends ConsumerWidget {
  final Customer customer;

  const CustomerPurchasesTab({super.key, required this.customer});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final purchases = ref.watch(customerPurchasesProvider(customer.id));

    if (purchases.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.receipt_long_outlined, size: 48, color: colors.textSecondary.withValues(alpha: 0.5)),
              const SizedBox(height: 12),
              Text('No Purchase History', style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary, fontSize: 16)),
              const SizedBox(height: 4),
              Text('Invoices and receipts for this account will appear here.', style: TextStyle(color: colors.textSecondary, fontSize: 13)),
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
            DataColumn(label: Text('Invoice #', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Description / Items', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
            DataColumn(label: Text('Payment Method', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
          ],
          rows: purchases.map((p) {
            return DataRow(
              cells: [
                DataCell(Text(p.id, style: const TextStyle(fontWeight: FontWeight.w600, fontFamily: 'monospace'))),
                DataCell(Text(p.date)),
                DataCell(Text(p.description, maxLines: 1, overflow: TextOverflow.ellipsis)),
                DataCell(Text('\$${p.amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold))),
                DataCell(Text(p.paymentMethod)),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: (p.status == 'Paid' ? colors.success : colors.primary).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      p.status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: p.status == 'Paid' ? colors.success : colors.primary,
                      ),
                    ),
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
