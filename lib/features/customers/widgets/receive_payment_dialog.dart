import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/models/customer.dart';
import '../providers/customers_providers.dart';

class ReceivePaymentDialog extends ConsumerStatefulWidget {
  final Customer customer;

  const ReceivePaymentDialog({super.key, required this.customer});

  static Future<void> show(BuildContext context, Customer customer) {
    return showDialog<void>(
      context: context,
      builder: (_) => ReceivePaymentDialog(customer: customer),
    );
  }

  @override
  ConsumerState<ReceivePaymentDialog> createState() => _ReceivePaymentDialogState();
}

class _ReceivePaymentDialogState extends ConsumerState<ReceivePaymentDialog> {
  late final TextEditingController _amountCtrl;
  late final TextEditingController _refCtrl;
  String _selectedMethod = 'Bank Transfer';

  static const List<String> _methods = [
    'Bank Transfer',
    'Card',
    'Cash',
    'PayNow QR',
  ];

  @override
  void initState() {
    super.initState();
    final defaultAmount = widget.customer.overdueAmount > 0
        ? widget.customer.overdueAmount
        : widget.customer.balance;
    _amountCtrl = TextEditingController(text: defaultAmount.toStringAsFixed(2));
    _refCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  double get _enteredAmount => double.tryParse(_amountCtrl.text.trim()) ?? 0.0;
  double get _remainingBalance => (widget.customer.balance - _enteredAmount).clamp(0.0, double.infinity);

  void _applyQuickAmount(double amount) {
    _amountCtrl.text = amount.toStringAsFixed(2);
    setState(() {});
  }

  Future<void> _submit() async {
    final amt = _enteredAmount;
    if (amt <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid payment amount greater than zero.')),
      );
      return;
    }

    await ref.read(customerCatalogProvider.notifier).receivePayment(
          widget.customer.id,
          amt,
          _selectedMethod,
          notes: _refCtrl.text.trim(),
        );

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Received \$${amt.toStringAsFixed(2)} via $_selectedMethod for ${widget.customer.name}',
          ),
          backgroundColor: context.appColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final c = widget.customer;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: colors.cardBackground,
      child: SizedBox(
        width: 500,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.payments_outlined, color: colors.primary, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Receive Account Payment', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: colors.textPrimary)),
                        Text(c.name, style: theme.textTheme.bodySmall?.copyWith(color: colors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  IconButton(icon: Icon(Icons.close, color: colors.textSecondary), onPressed: () => Navigator.of(context).pop()),
                ],
              ),
              const SizedBox(height: 16),

              // Balance Overview Pill
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.inputBackground,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: colors.borderLight),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total Balance', style: TextStyle(color: colors.textSecondary, fontSize: 11)),
                        Text('\$${c.balance.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary, fontSize: 16)),
                      ],
                    ),
                    if (c.isOverdue)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('Overdue Amount', style: TextStyle(color: colors.danger, fontSize: 11, fontWeight: FontWeight.bold)),
                          Text('\$${c.overdueAmount.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.bold, color: colors.danger, fontSize: 16)),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Payment Method Chips
              Text('Payment Method', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: colors.textPrimary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _methods.map((method) {
                  final isSelected = _selectedMethod == method;
                  return ChoiceChip(
                    label: Text(method),
                    selected: isSelected,
                    selectedColor: colors.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : colors.textPrimary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (val) => setState(() => _selectedMethod = method),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Amount Field
              TextField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Amount Received (\$)',
                  prefixText: '\$ ',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 8),

              // Quick Amount Chips
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  ActionChip(
                    label: const Text('Full Balance'),
                    onPressed: () => _applyQuickAmount(c.balance),
                  ),
                  if (c.overdueAmount > 0)
                    ActionChip(
                      label: Text('Overdue Only (\$${c.overdueAmount.toInt()})'),
                      backgroundColor: colors.danger.withValues(alpha: 0.1),
                      side: BorderSide(color: colors.danger.withValues(alpha: 0.3)),
                      labelStyle: TextStyle(color: colors.danger, fontWeight: FontWeight.bold),
                      onPressed: () => _applyQuickAmount(c.overdueAmount),
                    ),
                  ActionChip(
                    label: const Text('\$100'),
                    onPressed: () => _applyQuickAmount(100.0),
                  ),
                  ActionChip(
                    label: const Text('\$500'),
                    onPressed: () => _applyQuickAmount(500.0),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Reference / Notes
              TextField(
                controller: _refCtrl,
                decoration: InputDecoration(
                  labelText: 'Reference / Cheque # (optional)',
                  hintText: 'e.g. Bank Ref #4409 or Cheque #8812',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              // Remaining Balance Note
              Text(
                'Remaining Account Balance: \$${_remainingBalance.toStringAsFixed(2)}',
                style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 18),

              // Buttons
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 12,
                runSpacing: 8,
                children: [
                  OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                  ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.check, size: 18, color: Colors.white),
                    label: const Text('Record Payment', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
