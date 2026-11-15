import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../models/payment.dart';

class PaymentMethodGrid extends StatelessWidget {
  final PaymentMethod selectedMethod;
  final ValueChanged<PaymentMethod> onMethodSelected;
  final List<Payment> addedPayments;
  final double totalDue;
  final double currentAmount;
  final bool canAddPayment;
  final VoidCallback onAddPayment;
  final ValueChanged<int> onRemovePayment;

  const PaymentMethodGrid({
    super.key,
    required this.selectedMethod,
    required this.onMethodSelected,
    required this.addedPayments,
    required this.totalDue,
    required this.currentAmount,
    required this.canAddPayment,
    required this.onAddPayment,
    required this.onRemovePayment,
  });

  double get _totalPaid => addedPayments.fold(0.0, (sum, p) => sum + p.amount);
  double get _remaining => (totalDue - _totalPaid).clamp(0.0, double.infinity);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    final methods = [
      PaymentMethod.cash,
      PaymentMethod.card,
      PaymentMethod.payNow,
      PaymentMethod.bankTransfer,
      PaymentMethod.onAccount,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Select Payment Method',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),

        // Grid of payment method tiles
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: methods.map((method) {
            final isSelected = method == selectedMethod;
            return InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => onMethodSelected(method),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 146,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? colors.safetyOrange.withValues(alpha: 0.1)
                      : colors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? colors.safetyOrange : colors.cardBorder,
                    width: isSelected ? 2.0 : 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      method.icon,
                      color: isSelected ? colors.safetyOrange : colors.textPrimary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        method.label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                          color: isSelected ? colors.safetyOrange : null,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),

        // Add Payment Action Button
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 11),
            side: BorderSide(
              color: canAddPayment ? colors.safetyOrange : colors.cardBorder,
              width: 1.5,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            backgroundColor: canAddPayment
                ? colors.safetyOrange.withValues(alpha: 0.06)
                : Colors.transparent,
          ),
          onPressed: canAddPayment ? onAddPayment : null,
          icon: Icon(
            Icons.add,
            size: 18,
            color: canAddPayment ? colors.safetyOrange : colors.subtext,
          ),
          label: Text(
            'Add Payment (${Formatters.currency(currentAmount)})',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: canAddPayment ? colors.safetyOrange : colors.subtext,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Split Payments List Header & Status
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Split Payments (${addedPayments.length})',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.subtext,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _remaining > 0
                  ? 'Remaining: ${Formatters.currency(_remaining)}'
                  : 'Fully Paid ✓',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: _remaining > 0 ? colors.warning : colors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),

        // Added Payments List
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: colors.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colors.cardBorder),
            ),
            child: addedPayments.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        'No split payments added yet.\nClick "Add Payment" to split across methods.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.subtext,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    itemCount: addedPayments.length,
                    separatorBuilder: (_, _) => Divider(height: 1, color: colors.cardBorder),
                    itemBuilder: (context, index) {
                      final item = addedPayments[index];
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          radius: 14,
                          backgroundColor: colors.charcoal,
                          child: Icon(item.method.icon, color: Colors.white, size: 14),
                        ),
                        title: Text(
                          item.method.label,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              Formatters.currency(item.amount),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colors.priceColor,
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              icon: Icon(Icons.close, size: 16, color: colors.danger),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () => onRemovePayment(index),
                              tooltip: 'Remove payment',
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
