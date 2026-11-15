import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/customer.dart';
import '../../../shared/widgets/action_button.dart';
import '../../../shared/widgets/badge_chip.dart';
import '../providers/pos_providers.dart';
import 'cart_item_row.dart';

class CartPanel extends ConsumerWidget {
  final VoidCallback onOpenCustomerModal;
  final VoidCallback onOpenPaymentModal;
  final VoidCallback onHoldCart;

  const CartPanel({
    super.key,
    required this.onOpenCustomerModal,
    required this.onOpenPaymentModal,
    required this.onHoldCart,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final cart = ref.watch(cartProvider);
    final customer = ref.watch(selectedCustomerProvider);
    final subtotal = ref.watch(cartSubtotalProvider);
    final custDiscount = ref.watch(customerDiscountAmountProvider);
    final tax = ref.watch(cartTaxProvider);
    final total = ref.watch(cartTotalProvider);
    final itemCount = ref.watch(cartTotalCountProvider);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(left: BorderSide(color: colors.cardBorder, width: 1.5)),
      ),
      child: Column(
        children: [
          // Customer Account Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: colors.surfaceVariant,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.person, size: 18, color: colors.textPrimary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              customer.name,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (customer.tier != CustomerTier.retail) ...[
                        const SizedBox(height: 4),
                        BadgeChip(
                          label: '${customer.tier.label} (${customer.tier.defaultDiscountPercentage.toInt()}% off)',
                          backgroundColor: colors.safetyOrange.withValues(alpha: 0.15),
                          textColor: colors.safetyOrange,
                        ),
                      ],
                    ],
                  ),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    side: BorderSide(color: colors.cardBorder),
                    minimumSize: const Size(40, 40),
                  ),
                  onPressed: onOpenCustomerModal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Change'),
                      const SizedBox(width: 4),
                      Text(
                        '[F4]',
                        style: TextStyle(fontSize: 11, color: colors.subtext),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Items List
          Expanded(
            child: cart.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_cart_outlined, size: 64, color: colors.subtext),
                        const SizedBox(height: 12),
                        Text(
                          'Current Order is Empty',
                          style: theme.textTheme.titleMedium?.copyWith(color: colors.subtext),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Scan barcode or select items from catalog',
                          style: theme.textTheme.bodySmall?.copyWith(color: colors.subtext),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: cart.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return CartItemRow(
                        item: item,
                        onIncrement: () => ref.read(cartProvider.notifier).incrementQuantity(item.product.id),
                        onDecrement: () => ref.read(cartProvider.notifier).decrementQuantity(item.product.id),
                        onRemove: () => ref.read(cartProvider.notifier).removeProduct(item.product.id),
                      );
                    },
                  ),
          ),

          // Summary Calculations Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surfaceVariant,
              border: Border(top: BorderSide(color: colors.cardBorder)),
            ),
            child: Column(
              children: [
                _buildCalcLine('Subtotal ($itemCount items)', Formatters.currency(subtotal), theme),
                if (custDiscount > 0) ...[
                  const SizedBox(height: 6),
                  _buildCalcLine(
                    'Trade Discount (${customer.tier.defaultDiscountPercentage.toInt()}%)',
                    '-${Formatters.currency(custDiscount)}',
                    theme,
                    color: colors.success,
                  ),
                ],
                const SizedBox(height: 6),
                _buildCalcLine('Tax (8% Sales Tax)', Formatters.currency(tax), theme),
                const Divider(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'TOTAL DUE',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      Formatters.currency(total),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: colors.priceColor,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Action Buttons: Hold, Clear, Pay
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ActionButton(
                        label: 'Hold',
                        shortcutKey: 'F9',
                        icon: Icons.pause,
                        variant: ActionButtonVariant.outline,
                        onPressed: cart.isEmpty ? null : onHoldCart,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ActionButton(
                        label: 'Clear',
                        icon: Icons.clear_all,
                        variant: ActionButtonVariant.outline,
                        onPressed: cart.isEmpty
                            ? null
                            : () => ref.read(cartProvider.notifier).clearCart(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ActionButton(
                  label: 'CHECKOUT',
                  shortcutKey: 'F8',
                  icon: Icons.payment,
                  height: 56,
                  isExpanded: true,
                  variant: ActionButtonVariant.primary,
                  onPressed: cart.isEmpty ? null : onOpenPaymentModal,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalcLine(String label, String value, ThemeData theme, {Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: theme.textTheme.bodyMedium),
        Text(
          value,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
