import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/pos_providers.dart';
import 'product_card.dart';
import 'product_variant_modal.dart';

class ProductGrid extends ConsumerWidget {
  const ProductGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final productsAsync = ref.watch(filteredProductsProvider);

    return productsAsync.when(
      data: (products) {
        if (products.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 64, color: colors.subtext),
                const SizedBox(height: 16),
                Text(
                  'No matching hardware items found',
                  style: theme.textTheme.titleMedium?.copyWith(color: colors.subtext),
                ),
                const SizedBox(height: 8),
                Text(
                  'Try searching for another SKU, barcode, or category',
                  style: theme.textTheme.bodyMedium?.copyWith(color: colors.subtext),
                ),
              ],
            ),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            // Adaptive column calculation for desktop 1080p and smaller screens
            int crossAxisCount = 3;
            if (constraints.maxWidth > 1200) {
              crossAxisCount = 4;
            } else if (constraints.maxWidth < 700) {
              crossAxisCount = 2;
            }

            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.15,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return ProductCard(
                  product: product,
                  onAddToCart: () {
                    if (product.hasMultipleVariantsOrUnits) {
                      ProductVariantModal.show(context, product);
                    } else {
                      final customer = ref.read(selectedCustomerProvider);
                      ref.read(cartProvider.notifier).addProduct(
                            product,
                            customer: customer,
                          );
                    }
                  },
                );
              },
            );
          },
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (err, _) => Center(
        child: Text('Error loading catalog: $err'),
      ),
    );
  }
}
