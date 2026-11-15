import 'package:flutter/material.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/models/unit_option.dart';

import 'add_unit_dialog.dart';

class UnitsConversionTab extends StatefulWidget {
  final String baseUnit;
  final List<UnitOption> unitOptions;
  final ValueChanged<List<UnitOption>> onUnitOptionsChanged;

  const UnitsConversionTab({
    super.key,
    required this.baseUnit,
    required this.unitOptions,
    required this.onUnitOptionsChanged,
  });

  @override
  State<UnitsConversionTab> createState() => _UnitsConversionTabState();
}

class _UnitsConversionTabState extends State<UnitsConversionTab> {
  void _addUnitOption() {
    showDialog<void>(
      context: context,
      builder: (_) => AddUnitDialog(
        baseUnit: widget.baseUnit,
        onAdd: (newUnit) {
          widget.onUnitOptionsChanged([...widget.unitOptions, newUnit]);
        },
      ),
    );
  }

  void _removeUnit(int index) {
    if (widget.unitOptions.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('At least one unit option must be preserved.')),
      );
      return;
    }
    final list = List<UnitOption>.from(widget.unitOptions);
    list.removeAt(index);
    widget.onUnitOptionsChanged(list);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Units & Packaging',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _addUnitOption,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add Unit'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Sell by pieces, boxes, rolls, or bulk cartons with automatic conversion to base ${widget.baseUnit}.',
            style: theme.textTheme.bodySmall?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 16),

          // Unit Options List
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.unitOptions.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final opt = widget.unitOptions[index];
              final isBase = opt.qtyInBaseUnit == 1.0;

              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.cardBackground,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isBase ? colors.primary.withValues(alpha: 0.5) : colors.borderLight,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        isBase ? Icons.all_inbox : Icons.inventory_2_outlined,
                        color: colors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                opt.name.toUpperCase(),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colors.textPrimary,
                                ),
                              ),
                              if (isBase) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: colors.primary.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'BASE UNIT',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: colors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '1 ${opt.name} = ${opt.qtyInBaseUnit.toInt()} ${widget.baseUnit}',
                            style: theme.textTheme.bodySmall?.copyWith(color: colors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Retail: \$${opt.retailPrice.toStringAsFixed(2)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colors.primary,
                            ),
                          ),
                          Text(
                            'Contractor: \$${opt.contractorPrice.toStringAsFixed(2)}',
                            style: theme.textTheme.bodySmall?.copyWith(color: colors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    if (!isBase)
                      IconButton(
                        icon: Icon(Icons.delete_outline, size: 18, color: colors.danger),
                        tooltip: 'Remove Unit',
                        onPressed: () => _removeUnit(index),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
