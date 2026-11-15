import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum StockStatus {
  inStock('In Stock'),
  lowStock('Low Stock'),
  outOfStock('Out of Stock');

  final String defaultLabel;
  const StockStatus(this.defaultLabel);
}

class StatusChip extends StatelessWidget {
  final StockStatus status;
  final String? customLabel;
  final bool showIcon;

  const StatusChip({
    super.key,
    required this.status,
    this.customLabel,
    this.showIcon = true,
  });

  factory StatusChip.fromQuantity(double quantity, {double lowStockThreshold = 10}) {
    if (quantity <= 0) {
      return StatusChip(status: StockStatus.outOfStock, customLabel: 'Out of Stock');
    } else if (quantity <= lowStockThreshold) {
      return StatusChip(status: StockStatus.lowStock, customLabel: 'Low Stock (${quantity.toInt()})');
    } else {
      return StatusChip(status: StockStatus.inStock, customLabel: 'In Stock (${quantity.toInt()})');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    Color color;
    IconData icon;

    switch (status) {
      case StockStatus.inStock:
        color = colors.inStock;
        icon = Icons.check_circle_outline;
        break;
      case StockStatus.lowStock:
        color = colors.lowStock;
        icon = Icons.warning_amber_rounded;
        break;
      case StockStatus.outOfStock:
        color = colors.outOfStock;
        icon = Icons.cancel_outlined;
        break;
    }

    final label = customLabel ?? status.defaultLabel;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
