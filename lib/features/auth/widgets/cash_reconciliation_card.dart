import 'package:flutter/material.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';

class CashReconciliationCard extends StatelessWidget {
  final double floatAmount;
  final double cashSales;
  final double expectedCash;
  final TextEditingController countedCashController;
  final ValueChanged<String> onCountedChanged;
  final double variance;
  final bool hasVariance;

  const CashReconciliationCard({
    super.key,
    required this.floatAmount,
    required this.cashSales,
    required this.expectedCash,
    required this.countedCashController,
    required this.onCountedChanged,
    required this.variance,
    required this.hasVariance,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.inputBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'CASH DRAWER RECONCILIATION',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.0),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Cash Drawer #01',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: colors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Starting float and cash sales
          _buildSummaryLine('Starting Cash Float', '\$${floatAmount.toStringAsFixed(2)}', colors),
          const SizedBox(height: 6),
          _buildSummaryLine('Cash Sales Received', '+\$${cashSales.toStringAsFixed(2)}', colors),
          const SizedBox(height: 8),
          Divider(color: colors.borderLight),
          const SizedBox(height: 8),
          _buildSummaryLine(
            'Expected Cash in Drawer',
            '\$${expectedCash.toStringAsFixed(2)}',
            colors,
            isBold: true,
          ),
          const SizedBox(height: 16),

          // Counted cash input
          const Text('Counted Cash (Physical Count):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 8),
          TextField(
            controller: countedCashController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: onCountedChanged,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
            decoration: InputDecoration(
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 14, right: 8),
                child: Text('\$', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: colors.primary)),
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
              filled: true,
              fillColor: colors.cardBackground,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(height: 14),

          // Variance Banner (Red if non-zero!)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: hasVariance
                  ? colors.danger.withValues(alpha: 0.12)
                  : colors.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hasVariance ? colors.danger : colors.success,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        hasVariance ? Icons.warning_amber_rounded : Icons.check_circle,
                        color: hasVariance ? colors.danger : colors.success,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          hasVariance
                              ? (variance < 0 ? 'Cash Shortage' : 'Cash Overage')
                              : 'Cash Drawer Balanced',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: hasVariance ? colors.danger : colors.success,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${variance < 0 ? '-' : (variance > 0 ? '+' : '')}\$${variance.abs().toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    color: hasVariance ? colors.danger : colors.success,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryLine(String label, String value, AppColorsExtension colors, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold ? colors.textPrimary : colors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
