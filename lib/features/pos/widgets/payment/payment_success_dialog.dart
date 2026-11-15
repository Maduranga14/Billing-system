import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../models/order.dart';

class PaymentSuccessDialog extends StatefulWidget {
  final OrderReceipt receipt;
  final VoidCallback onNewSale;

  const PaymentSuccessDialog({
    super.key,
    required this.receipt,
    required this.onNewSale,
  });

  static Future<void> show(
    BuildContext context, {
    required OrderReceipt receipt,
    required VoidCallback onNewSale,
  }) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PaymentSuccessDialog(
        receipt: receipt,
        onNewSale: onNewSale,
      ),
    );
  }

  @override
  State<PaymentSuccessDialog> createState() => _PaymentSuccessDialogState();
}

class _PaymentSuccessDialogState extends State<PaymentSuccessDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.elasticOut,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _showStubToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final receipt = widget.receipt;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580),
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Animated Green Check Icon
              ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: colors.success.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 64,
                    color: colors.success,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Text(
                'Sale Completed!',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Receipt ${receipt.receiptNumber} • ${receipt.customer.name}',
                style: theme.textTheme.bodyMedium?.copyWith(color: colors.subtext),
              ),
              const SizedBox(height: 20),

              // Change Due Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: receipt.changeDue > 0
                      ? colors.success.withValues(alpha: 0.12)
                      : colors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: receipt.changeDue > 0 ? colors.success : colors.cardBorder,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CHANGE DUE',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.subtext,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                        Text(
                          Formatters.currency(receipt.changeDue),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: colors.success,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'TOTAL PAID',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.subtext,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                        Text(
                          Formatters.currency(receipt.total),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colors.priceColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Payments breakdown summary
              if (receipt.payments.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: colors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Payment Methods: ',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.subtext,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          receipt.payments
                              .map((p) => '${p.method.label} (${Formatters.currency(p.amount)})')
                              .join(' + '),
                          style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Action Buttons Row (Stubbed Print/Send)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _actionButton(
                    context,
                    label: 'Print Receipt',
                    icon: Icons.print_outlined,
                    onTap: () => _showStubToast('Printing customer receipt on POS-80 thermal printer...'),
                  ),
                  _actionButton(
                    context,
                    label: 'Email/WhatsApp',
                    icon: Icons.send_outlined,
                    onTap: () => _showStubToast('Digital receipt sent to customer WhatsApp and Email.'),
                  ),
                  _actionButton(
                    context,
                    label: 'Print Tax Invoice',
                    icon: Icons.receipt_long_outlined,
                    onTap: () => _showStubToast('Generating official GST Tax Invoice PDF...'),
                  ),
                  _actionButton(
                    context,
                    label: 'Delivery Order',
                    icon: Icons.local_shipping_outlined,
                    onTap: () => _showStubToast('Printing Delivery Order DO-${receipt.receiptNumber.substring(4)}...'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Primary "New Sale" Button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.safetyOrange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onNewSale();
                  },
                  icon: const Icon(Icons.add_shopping_cart, size: 22),
                  label: const Text(
                    'New Sale',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        side: BorderSide(color: colors.cardBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: onTap,
      icon: Icon(icon, size: 16, color: theme.colorScheme.onSurface),
      label: Text(label, style: theme.textTheme.labelMedium),
    );
  }
}
