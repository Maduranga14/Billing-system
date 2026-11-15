import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../models/product.dart';
import '../../../shared/widgets/status_chip.dart';
import '../providers/products_providers.dart';
import 'product_sortable_header.dart';

class ProductsDataTable extends ConsumerStatefulWidget {
  final List<Product> products;
  final ValueChanged<Product> onEdit;
  final ValueChanged<Product> onPrintLabel;
  final ValueChanged<Product> onAdjustStock;

  const ProductsDataTable({
    super.key,
    required this.products,
    required this.onEdit,
    required this.onPrintLabel,
    required this.onAdjustStock,
  });

  @override
  ConsumerState<ProductsDataTable> createState() => _ProductsDataTableState();
}

class _ProductsDataTableState extends ConsumerState<ProductsDataTable> {
  int? _hoveredIndex;

  DataColumn _col(String label, ProductSortColumn col, ProductSortColumn activeCol, bool isAsc, {bool numeric = false}) {
    return ProductSortableHeader(
      label: label,
      column: col,
      activeCol: activeCol,
      isAsc: isAsc,
      numeric: numeric,
      onTap: () {
        if (activeCol == col) {
          ref.read(productsSortAscendingProvider.notifier).toggle();
        } else {
          ref.read(productsSortColumnProvider.notifier).setColumn(col);
          ref.read(productsSortAscendingProvider.notifier).setAscending(true);
        }
      },
    ).toDataColumn(context);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final activeCol = ref.watch(productsSortColumnProvider);
    final isAsc = ref.watch(productsSortAscendingProvider);

    if (widget.products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 64, color: colors.textSecondary.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(
              'No products match your criteria',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search query, category, or supplier filter.',
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: DataTable(
                headingRowHeight: 52,
                dataRowMinHeight: 64,
                dataRowMaxHeight: 68,
                horizontalMargin: 20,
                columnSpacing: 24,
                showCheckboxColumn: false,
                headingRowColor: WidgetStateProperty.all(
                  colors.inputBackground.withValues(alpha: 0.8),
                ),
                columns: [
                  const DataColumn(label: Text('Thumbnail')),
                  _col('Name', ProductSortColumn.name, activeCol, isAsc),
                  _col('SKU', ProductSortColumn.sku, activeCol, isAsc),
                  _col('Barcode', ProductSortColumn.barcode, activeCol, isAsc),
                  _col('Category', ProductSortColumn.category, activeCol, isAsc),
                  _col('Stock', ProductSortColumn.stock, activeCol, isAsc),
                  _col('Cost', ProductSortColumn.cost, activeCol, isAsc, numeric: true),
                  _col('Retail Price', ProductSortColumn.retailPrice, activeCol, isAsc, numeric: true),
                  _col('Contractor Price', ProductSortColumn.contractorPrice, activeCol, isAsc, numeric: true),
                  const DataColumn(label: Text('Actions')),
                ],
                rows: List.generate(widget.products.length, (index) {
                  final p = widget.products[index];
                  final isHovered = _hoveredIndex == index;
                  final isEven = index.isEven;

                  final rowBgColor = isHovered
                      ? colors.primary.withValues(alpha: 0.08)
                      : (isEven ? colors.cardBackground : colors.inputBackground.withValues(alpha: 0.4));

                  return DataRow(
                    color: WidgetStateProperty.all(rowBgColor),
                    onSelectChanged: (_) => widget.onEdit(p),
                    cells: [
                      // Thumbnail
                      DataCell(
                        MouseRegion(
                          onEnter: (_) => setState(() => _hoveredIndex = index),
                          onExit: (_) => setState(() => _hoveredIndex = null),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: colors.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(p.icon, color: colors.primary, size: 22),
                          ),
                        ),
                      ),
                      // Name
                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              p.name,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (p.hasMultipleVariants)
                              Text(
                                '${p.variants.length} variants available',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                      // SKU
                      DataCell(
                        Text(
                          p.sku,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontFamily: 'monospace',
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      // Barcode
                      DataCell(
                        Text(
                          p.barcode,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontFamily: 'monospace',
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      // Category
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: colors.inputBackground,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: colors.borderLight),
                          ),
                          child: Text(
                            p.categoryName,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      // Stock (Qty + StatusChip)
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${p.stockQuantity.toInt()} ${p.baseUnit}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusChip.fromQuantity(p.stockQuantity),
                          ],
                        ),
                      ),
                      // Cost Price
                      DataCell(
                        Text(
                          '\$${p.costPrice.toStringAsFixed(2)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      // Retail Price (bold)
                      DataCell(
                        Text(
                          '\$${p.price.toStringAsFixed(2)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colors.primary,
                          ),
                        ),
                      ),
                      // Contractor Price
                      DataCell(
                        Text(
                          '\$${p.contractorPrice.toStringAsFixed(2)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      // Actions
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              tooltip: 'Edit Product',
                              color: colors.textSecondary,
                              hoverColor: colors.primary.withValues(alpha: 0.15),
                              onPressed: () => widget.onEdit(p),
                            ),
                            IconButton(
                              icon: const Icon(Icons.qr_code_2_outlined, size: 20),
                              tooltip: 'Print Label',
                              color: colors.textSecondary,
                              hoverColor: colors.primary.withValues(alpha: 0.15),
                              onPressed: () => widget.onPrintLabel(p),
                            ),
                            IconButton(
                              icon: const Icon(Icons.tune_outlined, size: 20),
                              tooltip: 'Adjust Stock',
                              color: colors.textSecondary,
                              hoverColor: colors.primary.withValues(alpha: 0.15),
                              onPressed: () => widget.onAdjustStock(p),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        );
      },
    );
  }
}

