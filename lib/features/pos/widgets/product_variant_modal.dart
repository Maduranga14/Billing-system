import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/customer.dart';
import '../../../models/product.dart';
import '../../../models/unit_option.dart';
import '../../../models/variant.dart';
import '../../../shared/widgets/badge_chip.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/quantity_stepper.dart';
import '../providers/pos_providers.dart';

class ProductVariantModal extends ConsumerStatefulWidget {
  final Product product;
  final bool isBottomSheet;

  const ProductVariantModal({super.key, required this.product, this.isBottomSheet = false});

  static Future<void> show(BuildContext context, Product product) async {
    final isNarrow = MediaQuery.of(context).size.width < 700;
    if (isNarrow) {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => ProductVariantModal(product: product, isBottomSheet: true),
      );
    } else {
      await showDialog<void>(
        context: context,
        builder: (_) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540, maxHeight: 660),
            child: ProductVariantModal(product: product, isBottomSheet: false),
          ),
        ),
      );
    }
  }

  @override
  ConsumerState<ProductVariantModal> createState() => _ProductVariantModalState();
}

class _ProductVariantModalState extends ConsumerState<ProductVariantModal> {
  late Variant _selectedVariant;
  late UnitOption _selectedUnit;
  double _quantity = 1.0;

  @override
  void initState() {
    super.initState();
    _selectedVariant = widget.product.defaultVariant;
    _selectedUnit = _selectedVariant.defaultUnit;
  }

  void _onVariantChanged(Variant variant) {
    setState(() {
      _selectedVariant = variant;
      final matching = variant.unitOptions.where((u) => u.name == _selectedUnit.name).firstOrNull;
      _selectedUnit = matching ?? variant.defaultUnit;
    });
  }

  void _handleAddToCart(Customer customer) {
    ref.read(cartProvider.notifier).addProduct(
      widget.product,
      variant: _selectedVariant,
      unit: _selectedUnit,
      quantity: _quantity,
      customer: customer,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final customer = ref.watch(selectedCustomerProvider);
    final isContractor = customer.priceTier == PriceTier.contractor;
    final unitPrice = isContractor ? _selectedUnit.contractorPrice : _selectedUnit.retailPrice;
    final lineTotal = unitPrice * _quantity;
    final isOutOfStock = _selectedVariant.isOutOfStock;

    final content = SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.isBottomSheet)
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(color: colors.cardBorder, borderRadius: BorderRadius.circular(10)),
              ),
            ),
          _buildHeader(theme, colors),
          const SizedBox(height: 16),
          if (widget.product.variants.length > 1) ...[
            _buildVariantSelector(theme, colors),
            const SizedBox(height: 16),
          ],
          _buildUnitSelector(theme, colors, isContractor),
          const SizedBox(height: 16),
          _buildQuantitySection(theme, colors),
          const SizedBox(height: 16),
          _buildSummaryBox(theme, colors, unitPrice, lineTotal),
          const SizedBox(height: 16),
          PrimaryButton(
            label: isOutOfStock ? 'Out of Stock' : 'Add to Cart  •  ${Formatters.currency(lineTotal)}',
            icon: Icons.add_shopping_cart,
            isExpanded: true,
            height: 56,
            onPressed: isOutOfStock ? null : () => _handleAddToCart(customer),
          ),
        ],
      ),
    );

    return widget.isBottomSheet
        ? Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SafeArea(child: content),
          )
        : Container(color: theme.colorScheme.surface, child: content);
  }

  Widget _buildHeader(ThemeData theme, AppColorsExtension colors) {
    final oos = _selectedVariant.isOutOfStock;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: colors.surfaceVariant,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.cardBorder),
          ),
          child: Icon(widget.product.icon, color: colors.safetyOrange, size: 28),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${widget.product.categoryName} • ${_selectedVariant.sku}',
                  style: theme.textTheme.labelSmall?.copyWith(color: colors.subtext, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(widget.product.name,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              BadgeChip(
                label: oos ? 'Out of Stock' : '${_selectedVariant.stockQuantity.toInt()} in stock',
                backgroundColor: (oos ? colors.danger : colors.success).withValues(alpha: 0.15),
                textColor: oos ? colors.danger : colors.success,
              ),
            ],
          ),
        ),
        IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop()),
      ],
    );
  }

  Widget _buildVariantSelector(ThemeData theme, AppColorsExtension colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('SELECT VARIANT (SIZE / GRADE)',
            style: theme.textTheme.labelSmall?.copyWith(color: colors.subtext, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.product.variants.map((v) {
            final sel = v.id == _selectedVariant.id;
            return ChoiceChip(
              label: Text(v.name),
              selected: sel,
              selectedColor: colors.safetyOrange,
              labelStyle: TextStyle(color: sel ? Colors.white : theme.colorScheme.onSurface, fontWeight: sel ? FontWeight.bold : FontWeight.w500),
              onSelected: (_) => _onVariantChanged(v),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildUnitSelector(ThemeData theme, AppColorsExtension colors, bool isContractor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('SELECT PACKAGING / UNIT',
            style: theme.textTheme.labelSmall?.copyWith(color: colors.subtext, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _selectedVariant.unitOptions.map((u) {
            final sel = u.name == _selectedUnit.name;
            final price = isContractor ? u.contractorPrice : u.retailPrice;
            return InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => setState(() => _selectedUnit = u),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 102,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  color: sel ? colors.safetyOrange.withValues(alpha: 0.12) : colors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: sel ? colors.safetyOrange : colors.cardBorder, width: sel ? 2 : 1),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(u.name.toUpperCase(),
                        style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold, color: sel ? colors.safetyOrange : null)),
                    const SizedBox(height: 2),
                    Text(Formatters.currency(price),
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800, color: colors.priceColor)),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildQuantitySection(ThemeData theme, AppColorsExtension colors) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('QUANTITY',
                style: theme.textTheme.labelSmall?.copyWith(color: colors.subtext, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
            const SizedBox(height: 2),
            Text('Unit: ${_selectedUnit.name}', style: theme.textTheme.bodySmall?.copyWith(color: colors.subtext)),
          ],
        ),
        QuantityStepper(value: _quantity, onChanged: (val) => setState(() => _quantity = val.clamp(1.0, 9999.0))),
      ],
    );
  }

  Widget _buildSummaryBox(ThemeData theme, AppColorsExtension colors, double unitPrice, double lineTotal) {
    final qtyStr = _quantity == _quantity.roundToDouble() ? _quantity.toInt().toString() : _quantity.toString();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(color: colors.surfaceVariant, borderRadius: BorderRadius.circular(12), border: Border.all(color: colors.cardBorder)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Line Total', style: theme.textTheme.bodyMedium),
              Text('$qtyStr × ${Formatters.currency(unitPrice)}', style: theme.textTheme.bodySmall?.copyWith(color: colors.subtext)),
            ],
          ),
          Text(Formatters.currency(lineTotal),
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900, color: colors.priceColor)),
        ],
      ),
    );
  }
}
