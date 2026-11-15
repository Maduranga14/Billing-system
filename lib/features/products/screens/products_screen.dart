import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../models/product.dart';
import '../providers/products_providers.dart';
import '../widgets/adjust_stock_dialog.dart';
import '../widgets/edit_drawer/product_edit_drawer.dart';
import '../widgets/print_label_dialog.dart';
import '../widgets/products_data_table.dart';
import '../widgets/products_top_bar.dart';

class ProductsScreen extends ConsumerWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final products = ref.watch(filteredProductCatalogProvider);
    final isDrawerOpen = ref.watch(isEditDrawerOpenProvider);
    final selectedProduct = ref.watch(selectedProductForEditProvider);

    return Scaffold(
      backgroundColor: colors.background,
      body: Stack(
        children: [
          // Main Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Bar Controls
              ProductsTopBar(
                onAddProduct: () {
                  ref.read(selectedProductForEditProvider.notifier).select(null);
                  ref.read(isEditDrawerOpenProvider.notifier).open();
                },
              ),

              // Data Table Area
              Expanded(
                child: ProductsDataTable(
                  products: products,
                  onEdit: (Product p) {
                    ref.read(selectedProductForEditProvider.notifier).select(p);
                    ref.read(isEditDrawerOpenProvider.notifier).open();
                  },
                  onPrintLabel: (Product p) {
                    PrintLabelDialog.show(context, p);
                  },
                  onAdjustStock: (Product p) {
                    AdjustStockDialog.show(context, p);
                  },
                ),
              ),
            ],
          ),

          // Drawer Backdrop (when drawer is open)
          if (isDrawerOpen)
            Positioned.fill(
              child: GestureDetector(
                onTap: () {
                  ref.read(isEditDrawerOpenProvider.notifier).close();
                },
                child: Container(
                  color: Colors.black.withValues(alpha: 0.35),
                ),
              ),
            ),

          // Right-side Edit Drawer
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            top: 0,
            bottom: 0,
            right: isDrawerOpen ? 0 : -560,
            child: ProductEditDrawer(
              product: selectedProduct,
              onClose: () {
                ref.read(isEditDrawerOpenProvider.notifier).close();
              },
            ),
          ),
        ],
      ),
    );
  }
}
