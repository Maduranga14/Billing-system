import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/models/customer.dart';
import 'package:pos_system/features/customers/providers/customers_providers.dart';

class CustomerQuotationsTab extends ConsumerWidget {
  final Customer customer;

  const CustomerQuotationsTab({super.key, required this.customer});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final quotations = ref.watch(customerQuotationsProvider(customer.id));

    if (quotations.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.request_quote_outlined, size: 48, color: colors.textSecondary.withValues(alpha: 0.5)),
              const SizedBox(height: 12),
              Text('No Active Quotations', style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary, fontSize: 16)),
              const SizedBox(height: 4),
              Text('Price estimates and project bids for this client will appear here.', style: TextStyle(color: colors.textSecondary, fontSize: 13)),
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
          columnSpacing: 24,
          horizontalMargin: 16,
          columns: const [
            DataColumn(label: Text('Quote #', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Date Created', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Expiry Date', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Estimated Total', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
            DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
          ],
          rows: quotations.map((q) {
            Color statusColor;
            if (q.status == 'Accepted') {
              statusColor = colors.success;
            } else if (q.status == 'Sent') {
              statusColor = colors.primary;
            } else {
              statusColor = colors.textSecondary;
            }

            return DataRow(
              cells: [
                DataCell(Text(q.id, style: const TextStyle(fontWeight: FontWeight.w600, fontFamily: 'monospace'))),
                DataCell(Text(q.date)),
                DataCell(Text(q.expiryDate)),
                DataCell(Text('\$${q.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold))),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      q.status,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: statusColor),
                    ),
                  ),
                ),
                DataCell(
                  TextButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Opening Quote ${q.id} for review')),
                      );
                    },
                    icon: const Icon(Icons.visibility_outlined, size: 16),
                    label: const Text('View'),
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
