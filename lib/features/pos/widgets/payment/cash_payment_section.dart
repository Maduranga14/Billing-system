import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';

class CashPaymentSection extends StatelessWidget {
  final double requiredAmount;
  final String tenderedInput;
  final ValueChanged<String> onInputChanged;

  const CashPaymentSection({
    super.key,
    required this.requiredAmount,
    required this.tenderedInput,
    required this.onInputChanged,
  });

  double get _tendered => double.tryParse(tenderedInput) ?? 0.0;
  double get _changeDue => (_tendered - requiredAmount).clamp(0.0, double.infinity);

  void _appendChar(String char) {
    if (char == '.' && tenderedInput.contains('.')) return;
    if (tenderedInput.contains('.') &&
        tenderedInput.split('.')[1].length >= 2) {
      return;
    }
    if (tenderedInput == '0' && char != '.') {
      onInputChanged(char);
    } else {
      onInputChanged(tenderedInput + char);
    }
  }

  void _backspace() {
    if (tenderedInput.isNotEmpty) {
      onInputChanged(tenderedInput.substring(0, tenderedInput.length - 1));
    }
  }

  void _clear() {
    onInputChanged('');
  }

  void _setAmount(double amount) {
    onInputChanged(amount.toStringAsFixed(2));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    final displayAmount = tenderedInput.isEmpty
        ? '0.00'
        : (double.tryParse(tenderedInput) != null
            ? (tenderedInput.endsWith('.')
                ? tenderedInput
                : (tenderedInput.contains('.') && tenderedInput.split('.')[1].length == 1
                    ? '${tenderedInput}0'
                    : tenderedInput))
            : tenderedInput);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Amount Received Box
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: colors.surfaceVariant,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.cardBorder),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Amount Received',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.subtext,
                ),
              ),
              Text(
                '\$$displayAmount',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: colors.safetyOrange,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Quick Amount Buttons ($10, $20, $50, $100, Exact)
        Row(
          children: [
            _quickButton(context, '\$10', () => _setAmount(10.0)),
            const SizedBox(width: 6),
            _quickButton(context, '\$20', () => _setAmount(20.0)),
            const SizedBox(width: 6),
            _quickButton(context, '\$50', () => _setAmount(50.0)),
            const SizedBox(width: 6),
            _quickButton(context, '\$100', () => _setAmount(100.0)),
            const SizedBox(width: 6),
            _quickButton(
              context,
              'Exact',
              () => _setAmount(requiredAmount),
              isHighlight: true,
            ),
          ],
        ),
        const SizedBox(height: 10),

        // 3x4 Numeric Keypad
        Expanded(
          child: _buildKeypad(context),
        ),
        const SizedBox(height: 8),

        // Live Change Due Line
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: _changeDue > 0
                ? colors.success.withValues(alpha: 0.12)
                : colors.surfaceVariant,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _changeDue > 0 ? colors.success : colors.cardBorder,
              width: _changeDue > 0 ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.change_circle_outlined,
                    color: _changeDue > 0 ? colors.success : colors.subtext,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Change Due',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: _changeDue > 0 ? colors.success : colors.subtext,
                    ),
                  ),
                ],
              ),
              Text(
                Formatters.currency(_changeDue),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: _changeDue > 0 ? colors.success : colors.subtext,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _quickButton(
    BuildContext context,
    String label,
    VoidCallback onTap, {
    bool isHighlight = false,
  }) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    return Expanded(
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 10),
          backgroundColor: isHighlight
              ? colors.safetyOrange.withValues(alpha: 0.1)
              : colors.surfaceVariant,
          side: BorderSide(
            color: isHighlight ? colors.safetyOrange : colors.cardBorder,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: onTap,
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: isHighlight ? colors.safetyOrange : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }

  Widget _buildKeypad(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    final rows = [
      ['7', '8', '9'],
      ['4', '5', '6'],
      ['1', '2', '3'],
      ['C', '0', '.'],
    ];

    return Column(
      children: [
        for (final row in rows)
          Expanded(
            child: Row(
              children: [
                for (final key in row)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(3.0),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: key == 'C'
                              ? colors.danger.withValues(alpha: 0.12)
                              : colors.surfaceVariant,
                          foregroundColor: key == 'C'
                              ? colors.danger
                              : theme.colorScheme.onSurface,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(color: colors.cardBorder),
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: () {
                          if (key == 'C') {
                            _clear();
                          } else {
                            _appendChar(key);
                          }
                        },
                        child: Text(
                          key,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: key == 'C' ? colors.danger : null,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        // Backspace row
        SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsets.all(3.0),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: colors.cardBorder),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: _backspace,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.backspace_outlined, size: 18, color: theme.colorScheme.onSurface),
                  const SizedBox(width: 8),
                  Text('Backspace', style: theme.textTheme.labelMedium),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
