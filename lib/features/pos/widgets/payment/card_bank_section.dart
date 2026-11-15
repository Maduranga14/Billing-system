import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../models/payment.dart';

class CardBankSection extends StatelessWidget {
  final PaymentMethod method;
  final double requiredAmount;

  const CardBankSection({
    super.key,
    required this.method,
    required this.requiredAmount,
  });

  @override
  Widget build(BuildContext context) {
    if (method == PaymentMethod.card) {
      return _buildCardTerminalView(context);
    }
    return _buildBankTransferView(context);
  }

  Widget _buildCardTerminalView(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.surfaceVariant,
              shape: BoxShape.circle,
              border: Border.all(color: colors.cardBorder, width: 2),
            ),
            child: Icon(Icons.contactless, size: 48, color: colors.safetyOrange),
          ),
          const SizedBox(height: 16),
          Text(
            'Payment Terminal Ready',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap, insert, or swipe credit/debit card on the EFTPOS terminal',
            style: theme.textTheme.bodyMedium?.copyWith(color: colors.subtext),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: colors.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colors.cardBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Terminal Amount: ', style: theme.textTheme.bodyMedium),
                Text(
                  Formatters.currency(requiredAmount),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: colors.safetyOrange,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _brandBadge('VISA', Colors.blue.shade900),
              const SizedBox(width: 8),
              _brandBadge('Mastercard', Colors.deepOrange.shade800),
              const SizedBox(width: 8),
              _brandBadge('NETS', Colors.red.shade700),
              const SizedBox(width: 8),
              _brandBadge('AMEX', Colors.blue.shade700),
            ],
          ),
        ],
      ),
    );
  }

  Widget _brandBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildBankTransferView(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.cardBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.account_balance, color: colors.safetyOrange, size: 28),
                const SizedBox(width: 12),
                Text(
                  'Bank Transfer Details',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),
            _infoRow(theme, colors, 'Bank Name', 'DBS Bank Ltd'),
            _infoRow(theme, colors, 'Account Name', 'ProBuild Hardware & Tools Pte Ltd'),
            _infoRow(theme, colors, 'Account Number', '012-345678-9 (Current)'),
            _infoRow(theme, colors, 'Bank Code / Branch', '7171 / 012'),
            _infoRow(theme, colors, 'Payable Amount', Formatters.currency(requiredAmount),
                isHighlight: true),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.safetyOrange.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colors.safetyOrange.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 18, color: colors.safetyOrange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Please verify incoming FAST/GIRO notification before completing sale.',
                      style: theme.textTheme.bodySmall?.copyWith(color: colors.charcoal),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
    ThemeData theme,
    AppColorsExtension colors,
    String label,
    String value, {
    bool isHighlight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: colors.subtext)),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: isHighlight ? colors.safetyOrange : null,
            ),
          ),
        ],
      ),
    );
  }
}
