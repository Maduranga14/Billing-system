import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class QuantityStepper extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final double step;
  final String? unit;

  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1.0,
    this.max = 9999.0,
    this.step = 1.0,
    this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    final canDecrement = value > min;
    final canIncrement = value < max;

    final displayValue = value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(1);

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Decrement Button (48px target)
          SizedBox(
            width: 48,
            height: 48,
            child: IconButton(
              icon: const Icon(Icons.remove, size: 20),
              tooltip: 'Decrease quantity',
              onPressed: canDecrement ? () => onChanged(value - step) : null,
              color: theme.colorScheme.onSurface,
              disabledColor: colors.subtext.withValues(alpha: 0.4),
            ),
          ),

          // Quantity Display
          Container(
            constraints: const BoxConstraints(minWidth: 54),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  displayValue,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (unit != null) ...[
                  const SizedBox(width: 4),
                  Text(
                    unit!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.subtext,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Increment Button (48px target)
          SizedBox(
            width: 48,
            height: 48,
            child: IconButton(
              icon: const Icon(Icons.add, size: 20),
              tooltip: 'Increase quantity',
              onPressed: canIncrement ? () => onChanged(value + step) : null,
              color: theme.colorScheme.onSurface,
              disabledColor: colors.subtext.withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }
}
