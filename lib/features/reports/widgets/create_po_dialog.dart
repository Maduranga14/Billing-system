import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/features/reports/models/dashboard_data.dart';
import 'package:pos_system/features/reports/providers/dashboard_providers.dart';

class CreatePoDialog {
  static void show(BuildContext context, WidgetRef ref, LowStockAlertItem item) {
    final colors = context.appColors;
    int qty = item.reorderQuantity;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final totalEst = qty * item.unitCost;

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: Row(
                children: [
                  Icon(Icons.add_business_outlined, color: colors.primary, size: 22),
                  const SizedBox(width: 10),
                  const Text('Create Purchase Order', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              content: SizedBox(
                width: 440,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text('SKU: ${item.sku}  •  Supplier: ${item.supplier}',
                        style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.inputBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Wrap(
                        spacing: 16,
                        runSpacing: 6,
                        children: [
                          Text('Current Stock: ${item.currentStock}', style: const TextStyle(fontSize: 12)),
                          Text('Min Level: ${item.minStock}', style: const TextStyle(fontSize: 12)),
                          Text('Unit Cost: \$${item.unitCost.toStringAsFixed(2)}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Reorder Quantity:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        Row(
                          children: [
                            IconButton.outlined(
                              icon: const Icon(Icons.remove, size: 16),
                              onPressed: qty > 1 ? () => setDialogState(() => qty -= 5) : null,
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                            IconButton.outlined(
                              icon: const Icon(Icons.add, size: 16),
                              onPressed: () => setDialogState(() => qty += 5),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Divider(color: colors.borderLight),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Estimated PO Total:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Text(
                          '\$${totalEst.toStringAsFixed(2)}',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: colors.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final messenger = ScaffoldMessenger.of(context);
                    final poNum = 'PO-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
                    ref.read(createdPurchaseOrdersProvider.notifier).addPo(poNum);
                    Navigator.of(dialogContext).pop();
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text('Purchase order $poNum created for $qty units of ${item.name}'),
                        backgroundColor: colors.success,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Confirm & Create PO'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
