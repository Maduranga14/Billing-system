import 'package:flutter/material.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/shared/widgets/status_chip.dart';

class StockReorderTab extends StatelessWidget {
  final double currentStock;
  final String baseUnit;
  final TextEditingController reorderLevelController;
  final TextEditingController shelfLocationController;

  const StockReorderTab({
    super.key,
    required this.currentStock,
    required this.baseUnit,
    required this.reorderLevelController,
    required this.shelfLocationController,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Stock Levels & Physical Location',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),

          // Current Stock Summary Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.cardBackground,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colors.borderLight),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Physical Stock',
                        style: theme.textTheme.bodySmall?.copyWith(color: colors.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${currentStock.toInt()} $baseUnit',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusChip.fromQuantity(currentStock),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Minimum Reorder Level Field
          TextFormField(
            controller: reorderLevelController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Minimum Reorder Threshold ($baseUnit)*',
              hintText: 'e.g. 10',
              helperText: 'Alerts cashier when stock falls below this threshold',
              prefixIcon: Icon(Icons.warning_amber_rounded, color: colors.warning),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Reorder level required';
              if (double.tryParse(v) == null) return 'Enter a valid number';
              return null;
            },
          ),
          const SizedBox(height: 18),

          // Bin / Shelf Location
          TextFormField(
            controller: shelfLocationController,
            decoration: InputDecoration(
              labelText: 'Warehouse / Shelf Location',
              hintText: 'e.g. Aisle 3, Bay B, Shelf 2',
              prefixIcon: Icon(Icons.place_outlined, color: colors.primary),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(height: 24),

          // Safety Stock Tip Box
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.inputBackground,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: colors.borderLight),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: colors.textSecondary, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Reorder levels trigger auto-flagging on both the Products grid and Purchasing restock reports.',
                    style: theme.textTheme.bodySmall?.copyWith(color: colors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
