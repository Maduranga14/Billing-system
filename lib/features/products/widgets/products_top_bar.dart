import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_extensions.dart';
import '../providers/products_providers.dart';

class ProductsTopBar extends ConsumerStatefulWidget {
  final VoidCallback onAddProduct;

  const ProductsTopBar({
    super.key,
    required this.onAddProduct,
  });

  @override
  ConsumerState<ProductsTopBar> createState() => _ProductsTopBarState();
}

class _ProductsTopBarState extends ConsumerState<ProductsTopBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(productsSearchQueryProvider),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final selectedCategory = ref.watch(productsCategoryFilterProvider);
    final selectedSupplier = ref.watch(productsSupplierFilterProvider);
    final lowStockOnly = ref.watch(productsLowStockFilterProvider);
    final categoriesAsync = ref.watch(productsCategoriesProvider);
    final suppliersAsync = ref.watch(productsSuppliersProvider);

    final categories = categoriesAsync.value ?? ['All'];
    final suppliers = suppliersAsync.value ?? ['All'];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        border: Border(
          bottom: BorderSide(color: colors.borderLight),
        ),
      ),
      child: Row(
        children: [
          // Search Field
          Expanded(
            flex: 3,
            child: SizedBox(
              height: 48,
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  ref.read(productsSearchQueryProvider.notifier).setQuery(val);
                },
                decoration: InputDecoration(
                  hintText: 'Search products by name, SKU, or barcode...',
                  hintStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                  prefixIcon: Icon(Icons.search, color: colors.textSecondary),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: colors.textSecondary, size: 20),
                          onPressed: () {
                            _searchController.clear();
                            ref.read(productsSearchQueryProvider.notifier).clear();
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: colors.inputBackground,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: colors.borderLight),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: colors.borderLight),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: colors.primary, width: 2),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Category Dropdown
          Expanded(
            flex: 2,
            child: _buildDropdown(
              label: 'Category',
              value: categories.contains(selectedCategory) ? selectedCategory : 'All',
              items: categories,
              onChanged: (val) {
                if (val != null) {
                  ref.read(productsCategoryFilterProvider.notifier).setCategory(val);
                }
              },
            ),
          ),
          const SizedBox(width: 14),

          // Supplier Dropdown
          Expanded(
            flex: 2,
            child: _buildDropdown(
              label: 'Supplier',
              value: suppliers.contains(selectedSupplier) ? selectedSupplier : 'All',
              items: suppliers,
              onChanged: (val) {
                if (val != null) {
                  ref.read(productsSupplierFilterProvider.notifier).setSupplier(val);
                }
              },
            ),
          ),
          const SizedBox(width: 16),

          // Low Stock Only Switch
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: lowStockOnly
                  ? colors.warning.withValues(alpha: 0.12)
                  : colors.inputBackground,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: lowStockOnly
                    ? colors.warning.withValues(alpha: 0.5)
                    : colors.borderLight,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 20,
                  color: lowStockOnly ? colors.warning : colors.textSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Low stock only',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: lowStockOnly ? FontWeight.w600 : FontWeight.normal,
                    color: lowStockOnly ? colors.warning : colors.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Switch(
                  value: lowStockOnly,
                  activeThumbColor: colors.warning,
                  onChanged: (val) {
                    ref.read(productsLowStockFilterProvider.notifier).setLowStockOnly(val);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // Add Product Button
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: widget.onAddProduct,
              icon: const Icon(Icons.add, size: 20, color: Colors.white),
              label: const Text(
                'Add Product',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: colors.inputBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.borderLight),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.contains(value) ? value : items.first,
          isExpanded: true,
          icon: Icon(Icons.arrow_drop_down, color: colors.textSecondary),
          dropdownColor: colors.cardBackground,
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item == 'All' ? 'All ${label}s' : item,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
