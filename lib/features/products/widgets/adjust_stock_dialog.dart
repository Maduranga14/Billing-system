import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../models/product.dart';
import '../../../models/variant.dart';
import '../providers/products_providers.dart';

class AdjustStockDialog extends ConsumerStatefulWidget {
  final Product product;

  const AdjustStockDialog({
    super.key,
    required this.product,
  });

  static Future<void> show(BuildContext context, Product product) {
    return showDialog<void>(
      context: context,
      builder: (_) => AdjustStockDialog(product: product),
    );
  }

  @override
  ConsumerState<AdjustStockDialog> createState() => _AdjustStockDialogState();
}

class _AdjustStockDialogState extends ConsumerState<AdjustStockDialog> {
  late Variant _selectedVariant;
  int _adjustmentMode = 0; // 0: Add (+), 1: Deduct (-), 2: Set New (=)
  late final TextEditingController _qtyController;
  late final TextEditingController _notesController;

  static const List<String> _reasons = [
    'Received from Supplier (Stock In)',
    'Inventory Recount / Stocktake',
    'Damaged / Broken Goods',
    'Customer Return',
    'Internal Store Use',
    'Theft / Loss',
  ];
  String _selectedReason = _reasons.first;

  @override
  void initState() {
    super.initState();
    _selectedVariant = widget.product.defaultVariant;
    _qtyController = TextEditingController(text: '10');
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double get _currentStock => _selectedVariant.stockQuantity;
  double get _inputQty => double.tryParse(_qtyController.text.trim()) ?? 0.0;

  double get _delta {
    if (_adjustmentMode == 0) return _inputQty;
    if (_adjustmentMode == 1) return -_inputQty;
    return _inputQty - _currentStock;
  }

  double get _resultingStock {
    if (_adjustmentMode == 0) return _currentStock + _inputQty;
    if (_adjustmentMode == 1) return (_currentStock - _inputQty).clamp(0.0, 999999.0);
    return _inputQty.clamp(0.0, 999999.0);
  }

  Future<void> _submit() async {
    final note = _notesController.text.isNotEmpty ? ' (${_notesController.text})' : '';
    await ref.read(productCatalogProvider.notifier).adjustStock(
          widget.product.id,
          _delta,
          '$_selectedReason$note',
          variantId: _selectedVariant.id,
        );

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Stock updated for ${widget.product.name} (${_resultingStock.toInt()} ${widget.product.baseUnit})'),
          backgroundColor: context.appColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: colors.cardBackground,
      child: SizedBox(
        width: 500,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.tune, color: colors.primary, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Adjust Stock', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: colors.textPrimary)),
                        Text(widget.product.name, style: theme.textTheme.bodySmall?.copyWith(color: colors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  IconButton(icon: Icon(Icons.close, color: colors.textSecondary), onPressed: () => Navigator.of(context).pop()),
                ],
              ),
              const SizedBox(height: 16),

              // Variant selector
              if (widget.product.variants.length > 1) ...[
                Text('Variant', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: colors.textPrimary)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: colors.borderLight)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<Variant>(
                      value: _selectedVariant,
                      isExpanded: true,
                      items: widget.product.variants.map((v) => DropdownMenuItem(value: v, child: Text('${v.name} (Current: ${v.stockQuantity.toInt()})'))).toList(),
                      onChanged: (val) => val != null ? setState(() => _selectedVariant = val) : null,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Mode Tabs: Add (+), Deduct (-), Set (=)
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Add (+)')),
                  ButtonSegment(value: 1, label: Text('Deduct (-)')),
                  ButtonSegment(value: 2, label: Text('Set (=)')),
                ],
                selected: {_adjustmentMode},
                onSelectionChanged: (val) => setState(() => _adjustmentMode = val.first),
              ),
              const SizedBox(height: 14),

              // Current & New Preview
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(color: colors.inputBackground, borderRadius: BorderRadius.circular(8), border: Border.all(color: colors.borderLight)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text('Current: ${_currentStock.toInt()} ${widget.product.baseUnit}', style: TextStyle(color: colors.textSecondary), overflow: TextOverflow.ellipsis)),
                    Text('New: ${_resultingStock.toInt()} ${widget.product.baseUnit}', style: TextStyle(fontWeight: FontWeight.bold, color: _delta >= 0 ? colors.success : colors.danger)),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Quantity Field
              TextField(
                controller: _qtyController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: _adjustmentMode == 2 ? 'New Total Quantity' : 'Quantity to Adjust',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  suffixText: widget.product.baseUnit,
                ),
              ),
              const SizedBox(height: 14),

              // Reason Dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedReason,
                isExpanded: true,
                decoration: InputDecoration(labelText: 'Reason for Adjustment', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                items: _reasons.map((r) => DropdownMenuItem(value: r, child: Text(r, overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (val) => val != null ? setState(() => _selectedReason = val) : null,
              ),
              const SizedBox(height: 14),

              // Notes
              TextField(
                controller: _notesController,
                decoration: InputDecoration(labelText: 'Reference / Notes (optional)', hintText: 'e.g. PO #1042 or stocktake', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
              ),
              const SizedBox(height: 18),

              // Buttons
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 12,
                runSpacing: 8,
                children: [
                  OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                  ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(backgroundColor: colors.primary, foregroundColor: Colors.white),
                    child: const Text('Confirm Adjustment'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
