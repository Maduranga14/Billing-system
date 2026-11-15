import 'package:flutter/material.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/models/unit_option.dart';
import 'package:pos_system/models/variant.dart';

class VariantsTab extends StatefulWidget {
  final List<Variant> variants;
  final ValueChanged<List<Variant>> onVariantsChanged;
  final double defaultRetailPrice;
  final double defaultContractorPrice;
  final String baseUnit;

  const VariantsTab({
    super.key,
    required this.variants,
    required this.onVariantsChanged,
    required this.defaultRetailPrice,
    required this.defaultContractorPrice,
    required this.baseUnit,
  });

  @override
  State<VariantsTab> createState() => _VariantsTabState();
}

class _VariantsTabState extends State<VariantsTab> {
  void _addVariant() {
    final newId = 'v_${DateTime.now().millisecondsSinceEpoch}';
    final count = widget.variants.length + 1;
    final newVariant = Variant(
      id: newId,
      name: 'Variant $count',
      sku: 'SKU-$count',
      barcode: '888000${100 + count}',
      attributes: {'size': 'Standard', 'grade': 'Grade A'},
      stockQuantity: 20.0,
      costPrice: 10.0,
      unitOptions: [
        UnitOption(
          name: widget.baseUnit,
          qtyInBaseUnit: 1.0,
          retailPrice: widget.defaultRetailPrice,
          contractorPrice: widget.defaultContractorPrice,
        ),
      ],
    );

    widget.onVariantsChanged([...widget.variants, newVariant]);
  }

  void _removeVariant(int index) {
    if (widget.variants.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('At least one variant is required.')),
      );
      return;
    }
    final list = List<Variant>.from(widget.variants);
    list.removeAt(index);
    widget.onVariantsChanged(list);
  }

  void _editVariant(int index, Variant variant) {
    showDialog<void>(
      context: context,
      builder: (_) => _EditVariantDialog(
        variant: variant,
        baseUnit: widget.baseUnit,
        onSave: (updated) {
          final list = List<Variant>.from(widget.variants);
          list[index] = updated;
          widget.onVariantsChanged(list);
        },
      ),
    );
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
                  'Product Variants (${widget.variants.length})',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _addVariant,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add Variant'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Define sizes, grades, colors, or specifications for this item.',
            style: theme.textTheme.bodySmall?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 16),

          // Variants List / Table
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.variants.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final v = widget.variants[index];
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.cardBackground,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: colors.borderLight),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            v.name,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'SKU: ${v.sku} | Barcode: ${v.barcode}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontFamily: 'monospace',
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Stock: ${v.stockQuantity.toInt()}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                          Text(
                            'Cost: \$${v.costPrice.toStringAsFixed(2)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      tooltip: 'Edit Variant',
                      onPressed: () => _editVariant(index, v),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_outline, size: 18, color: colors.danger),
                      tooltip: 'Remove',
                      onPressed: () => _removeVariant(index),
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

class _EditVariantDialog extends StatefulWidget {
  final Variant variant;
  final String baseUnit;
  final ValueChanged<Variant> onSave;

  const _EditVariantDialog({
    required this.variant,
    required this.baseUnit,
    required this.onSave,
  });

  @override
  State<_EditVariantDialog> createState() => _EditVariantDialogState();
}

class _EditVariantDialogState extends State<_EditVariantDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _skuCtrl;
  late final TextEditingController _barcodeCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _costCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.variant.name);
    _skuCtrl = TextEditingController(text: widget.variant.sku);
    _barcodeCtrl = TextEditingController(text: widget.variant.barcode);
    _stockCtrl = TextEditingController(text: widget.variant.stockQuantity.toStringAsFixed(0));
    _costCtrl = TextEditingController(text: widget.variant.costPrice.toStringAsFixed(2));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _skuCtrl.dispose();
    _barcodeCtrl.dispose();
    _stockCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final updated = widget.variant.copyWith(
      name: _nameCtrl.text.trim(),
      sku: _skuCtrl.text.trim(),
      barcode: _barcodeCtrl.text.trim(),
      stockQuantity: double.tryParse(_stockCtrl.text.trim()) ?? widget.variant.stockQuantity,
      costPrice: double.tryParse(_costCtrl.text.trim()) ?? widget.variant.costPrice,
    );
    widget.onSave(updated);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Variant'),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Variant Name (e.g. M8 x 50mm Zinc)')),
            const SizedBox(height: 10),
            TextField(controller: _skuCtrl, decoration: const InputDecoration(labelText: 'Variant SKU')),
            const SizedBox(height: 10),
            TextField(controller: _barcodeCtrl, decoration: const InputDecoration(labelText: 'Variant Barcode')),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: TextField(controller: _stockCtrl, decoration: const InputDecoration(labelText: 'Stock Qty'))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: _costCtrl, decoration: const InputDecoration(labelText: 'Cost Price (\$)'))),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(onPressed: _save, child: const Text('Save Variant')),
      ],
    );
  }
}
