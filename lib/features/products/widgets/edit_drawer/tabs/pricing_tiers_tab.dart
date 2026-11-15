import 'package:flutter/material.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/models/product.dart';

class PricingTiersTab extends StatefulWidget {
  final TextEditingController retailPriceController;
  final TextEditingController contractorPriceController;
  final TextEditingController costPriceController;
  final List<QuantityBreak> quantityBreaks;
  final ValueChanged<List<QuantityBreak>> onQuantityBreaksChanged;

  const PricingTiersTab({
    super.key,
    required this.retailPriceController,
    required this.contractorPriceController,
    required this.costPriceController,
    required this.quantityBreaks,
    required this.onQuantityBreaksChanged,
  });

  @override
  State<PricingTiersTab> createState() => _PricingTiersTabState();
}

class _PricingTiersTabState extends State<PricingTiersTab> {
  void _addTier() {
    final lastMin = widget.quantityBreaks.isNotEmpty ? widget.quantityBreaks.last.minQty : 10;
    final nextMin = lastMin + 20;
    final nextDisc = (widget.quantityBreaks.isNotEmpty ? widget.quantityBreaks.last.discountPercent : 5.0) + 5.0;

    widget.onQuantityBreaksChanged([
      ...widget.quantityBreaks,
      QuantityBreak(minQty: nextMin, discountPercent: nextDisc),
    ]);
  }

  void _removeTier(int index) {
    final list = List<QuantityBreak>.from(widget.quantityBreaks);
    list.removeAt(index);
    widget.onQuantityBreaksChanged(list);
  }

  double get _retail => double.tryParse(widget.retailPriceController.text) ?? 0.0;
  double get _cost => double.tryParse(widget.costPriceController.text) ?? 0.0;

  double get _retailMargin {
    if (_retail <= 0) return 0.0;
    return ((_retail - _cost) / _retail * 100).clamp(-100.0, 100.0);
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
          Text(
            'Base Pricing & Margins',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),

          // Price Fields
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: widget.retailPriceController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Retail Price (\$)*',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  validator: (v) => (double.tryParse(v ?? '') == null) ? 'Enter valid price' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: widget.contractorPriceController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Contractor Price (\$)*',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  validator: (v) => (double.tryParse(v ?? '') == null) ? 'Enter valid price' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          TextFormField(
            controller: widget.costPriceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Cost / Buy Price (\$)',
              prefixText: '\$ ',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(height: 12),

          // Margin Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Retail Gross Margin',
                  style: TextStyle(fontWeight: FontWeight.w600, color: colors.textPrimary),
                ),
                Text(
                  '${_retailMargin.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _retailMargin >= 25 ? colors.success : colors.warning,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Quantity Breaks Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Volume Quantity Breaks',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: _addTier,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add Tier'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Offer automatic volume discounts for bulk wholesale and trade purchases.',
            style: theme.textTheme.bodySmall?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 14),

          if (widget.quantityBreaks.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text('No volume tiers configured.', style: TextStyle(color: colors.textSecondary)),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.quantityBreaks.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final qb = widget.quantityBreaks[index];
                final discountedPrice = _retail * (1 - qb.discountPercent / 100);

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: colors.cardBackground,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: colors.borderLight),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${qb.minQty}+ units',
                          style: TextStyle(fontWeight: FontWeight.bold, color: colors.primary, fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          '${qb.discountPercent.toInt()}% Off (\$${discountedPrice.toStringAsFixed(2)} / ea)',
                          style: TextStyle(fontWeight: FontWeight.w600, color: colors.textPrimary),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_outline, size: 18, color: colors.danger),
                        onPressed: () => _removeTier(index),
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
