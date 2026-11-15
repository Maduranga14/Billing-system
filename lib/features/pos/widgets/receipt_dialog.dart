import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/order.dart';

class ReceiptDialog extends StatelessWidget {
  final OrderReceipt receipt;

  const ReceiptDialog({super.key, required this.receipt});

  static void show(BuildContext context, OrderReceipt receipt) {
    showDialog(
      context: context,
      builder: (_) => ReceiptDialog(receipt: receipt),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Icon(Icons.check_circle, color: colors.success, size: 28),
          const SizedBox(width: 8),
          const Text('Sale Complete'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Receipt: ${receipt.receiptNumber}',
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Total Paid: ${Formatters.currency(receipt.total)} (${receipt.paymentMethod.label})',
            style: theme.textTheme.bodyMedium,
          ),
          if (receipt.changeDue > 0) ...[
            const SizedBox(height: 6),
            Text(
              'Change Given: ${Formatters.currency(receipt.changeDue)}',
              style: theme.textTheme.titleSmall?.copyWith(
                color: colors.success,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
      actions: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: colors.charcoal),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close Receipt'),
        ),
      ],
    );
  }
}
