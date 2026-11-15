import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../../models/order.dart';
import '../providers/pos_providers.dart';
import 'payment/account_payment_section.dart';
import 'payment/card_bank_section.dart';
import 'payment/cash_payment_section.dart';
import 'payment/payment_method_grid.dart';
import 'payment/payment_success_dialog.dart';
import 'payment/qr_payment_section.dart';

class PaymentModal extends ConsumerStatefulWidget {
  const PaymentModal({super.key});

  @override
  ConsumerState<PaymentModal> createState() => _PaymentModalState();
}

class _PaymentModalState extends ConsumerState<PaymentModal> {
  PaymentMethod _selectedMethod = PaymentMethod.cash;
  final List<Payment> _addedPayments = [];
  String _tenderedInput = '';

  double get _totalPaid => _addedPayments.fold(0.0, (sum, p) => sum + p.amount);
  double _getRemaining(double total) => (total - _totalPaid).clamp(0.0, double.infinity);

  double _getCurrentMethodAmount(double remaining) {
    if (_selectedMethod == PaymentMethod.cash) {
      return double.tryParse(_tenderedInput) ?? remaining;
    }
    return remaining;
  }

  bool _isCurrentMethodValid(double remaining) {
    final customer = ref.read(selectedCustomerProvider);
    final amt = _getCurrentMethodAmount(remaining);
    if (amt <= 0) return false;
    if (_selectedMethod == PaymentMethod.onAccount) {
      if (!customer.isContractor || amt > customer.availableCredit) return false;
    }
    return true;
  }

  bool _canAddPayment(double remaining) =>
      remaining > 0 && _isCurrentMethodValid(remaining);

  void _handleAddPayment(double remaining) {
    if (!_canAddPayment(remaining)) return;
    final amt = _getCurrentMethodAmount(remaining).clamp(0.0, remaining);
    setState(() {
      _addedPayments.add(Payment(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        method: _selectedMethod,
        amount: amt,
        timestamp: DateTime.now(),
      ));
      _tenderedInput = '';
    });
  }

  bool _isFullyPaid(double total) {
    final remaining = _getRemaining(total);
    if (remaining <= 0.001) return true;
    if (_isCurrentMethodValid(remaining)) {
      final amt = _getCurrentMethodAmount(remaining);
      if (_selectedMethod == PaymentMethod.cash) return amt >= remaining - 0.001;
      return true;
    }
    return false;
  }

  double _calculateChangeDue(double total) {
    final remaining = _getRemaining(total);
    if (_selectedMethod == PaymentMethod.cash) {
      final cashVal = double.tryParse(_tenderedInput) ?? 0.0;
      if (cashVal > remaining) return cashVal - remaining;
    }
    return 0.0;
  }

  Future<void> _processOrder(double total) async {
    final cart = ref.read(cartProvider);
    final customer = ref.read(selectedCustomerProvider);
    final remaining = _getRemaining(total);
    final allPayments = List<Payment>.from(_addedPayments);
    final changeDue = _calculateChangeDue(total);

    if (remaining > 0.001) {
      allPayments.add(Payment(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        method: _selectedMethod,
        amount: remaining,
        timestamp: DateTime.now(),
      ));
    }

    final primaryMethod = allPayments.isNotEmpty ? allPayments.first.method : _selectedMethod;
    final totalTendered = allPayments.fold(0.0, (s, p) => s + p.amount) + changeDue;

    final receipt = OrderReceipt(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      receiptNumber: 'REC-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}',
      items: List.from(cart),
      customer: customer,
      subtotal: ref.read(cartSubtotalProvider),
      tax: ref.read(cartTaxProvider),
      discount: ref.read(customerDiscountAmountProvider),
      total: total,
      paymentMethod: primaryMethod,
      amountTendered: totalTendered,
      changeDue: changeDue,
      timestamp: DateTime.now(),
      payments: allPayments,
    );

    await ref.read(orderRepositoryProvider).saveOrder(receipt);
    for (final item in cart) {
      await ref.read(productRepositoryProvider).updateStock(item.product.id, item.quantity);
    }

    ref.read(cartProvider.notifier).clearCart();
    ref.read(selectedCustomerProvider.notifier).reset();

    if (mounted) {
      Navigator.of(context).pop();
      PaymentSuccessDialog.show(context, receipt: receipt, onNewSale: () {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final total = ref.watch(cartTotalProvider);
    final customer = ref.watch(selectedCustomerProvider);
    final remaining = _getRemaining(total);
    final isFullyPaid = _isFullyPaid(total);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top: Total Due in very large bold text
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TOTAL DUE',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.subtext,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          )),
                      Text(Formatters.currency(total),
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: colors.priceColor,
                          )),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const Divider(height: 20),

              // Two-column layout
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 4,
                      child: PaymentMethodGrid(
                        selectedMethod: _selectedMethod,
                        onMethodSelected: (m) => setState(() {
                          _selectedMethod = m;
                          _tenderedInput = '';
                        }),
                        addedPayments: _addedPayments,
                        totalDue: total,
                        currentAmount: _getCurrentMethodAmount(remaining).clamp(0.0, remaining),
                        canAddPayment: _canAddPayment(remaining),
                        onAddPayment: () => _handleAddPayment(remaining),
                        onRemovePayment: (i) => setState(() => _addedPayments.removeAt(i)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 5,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.cardBorder),
                        ),
                        child: _buildRightSection(remaining, customer),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Footer: Cancel and large orange "Complete Sale" button
              Row(
                children: [
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      side: BorderSide(color: colors.cardBorder),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('Cancel', style: theme.textTheme.labelLarge),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.safetyOrange,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: colors.subtext.withValues(alpha: 0.25),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: isFullyPaid ? () => _processOrder(total) : null,
                        icon: const Icon(Icons.check_circle_outline, size: 22),
                        label: Text(
                          isFullyPaid
                              ? 'Complete Sale (${Formatters.currency(total)})'
                              : 'Complete Sale (Awaiting Payment)',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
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

  Widget _buildRightSection(double remaining, customer) {
    switch (_selectedMethod) {
      case PaymentMethod.cash:
        return CashPaymentSection(
          requiredAmount: remaining,
          tenderedInput: _tenderedInput,
          onInputChanged: (val) => setState(() => _tenderedInput = val),
        );
      case PaymentMethod.onAccount:
        return AccountPaymentSection(customer: customer, requiredAmount: remaining);
      case PaymentMethod.payNow:
        return QrPaymentSection(requiredAmount: remaining);
      case PaymentMethod.card:
      case PaymentMethod.bankTransfer:
        return CardBankSection(method: _selectedMethod, requiredAmount: remaining);
    }
  }
}
