import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../../models/product.dart';

enum ProductSortColumn {
  name,
  sku,
  barcode,
  category,
  stock,
  cost,
  retailPrice,
  contractorPrice,
}

class ProductsSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
  void clear() => state = '';
}

final productsSearchQueryProvider =
    NotifierProvider<ProductsSearchQueryNotifier, String>(
  ProductsSearchQueryNotifier.new,
);

class ProductsCategoryFilterNotifier extends Notifier<String> {
  @override
  String build() => 'All';

  void setCategory(String category) => state = category;
}

final productsCategoryFilterProvider =
    NotifierProvider<ProductsCategoryFilterNotifier, String>(
  ProductsCategoryFilterNotifier.new,
);

class ProductsSupplierFilterNotifier extends Notifier<String> {
  @override
  String build() => 'All';

  void setSupplier(String supplier) => state = supplier;
}

final productsSupplierFilterProvider =
    NotifierProvider<ProductsSupplierFilterNotifier, String>(
  ProductsSupplierFilterNotifier.new,
);

class ProductsLowStockFilterNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
  void setLowStockOnly(bool value) => state = value;
}

final productsLowStockFilterProvider =
    NotifierProvider<ProductsLowStockFilterNotifier, bool>(
  ProductsLowStockFilterNotifier.new,
);

class ProductsSortColumnNotifier extends Notifier<ProductSortColumn> {
  @override
  ProductSortColumn build() => ProductSortColumn.name;

  void setColumn(ProductSortColumn column) => state = column;
}

final productsSortColumnProvider =
    NotifierProvider<ProductsSortColumnNotifier, ProductSortColumn>(
  ProductsSortColumnNotifier.new,
);

class ProductsSortAscendingNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
  void setAscending(bool value) => state = value;
}

final productsSortAscendingProvider =
    NotifierProvider<ProductsSortAscendingNotifier, bool>(
  ProductsSortAscendingNotifier.new,
);

class ProductCatalogNotifier extends AsyncNotifier<List<Product>> {
  @override
  Future<List<Product>> build() async {
    final repo = ref.watch(productRepositoryProvider);
    return repo.getProducts();
  }

  Future<void> reload() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(productRepositoryProvider);
      return repo.getProducts();
    });
  }

  Future<void> saveProduct(Product product) async {
    final repo = ref.read(productRepositoryProvider);
    await repo.saveProduct(product);
    await reload();
  }

  Future<void> deleteProduct(String productId) async {
    final repo = ref.read(productRepositoryProvider);
    await repo.deleteProduct(productId);
    await reload();
  }

  Future<void> adjustStock(
    String productId,
    double delta,
    String reason, {
    String? variantId,
  }) async {
    final repo = ref.read(productRepositoryProvider);
    await repo.adjustStock(productId, delta, reason, variantId: variantId);
    await reload();
  }
}

final productCatalogProvider =
    AsyncNotifierProvider<ProductCatalogNotifier, List<Product>>(
  ProductCatalogNotifier.new,
);

final productsCategoriesProvider = FutureProvider<List<String>>((ref) async {
  final repo = ref.watch(productRepositoryProvider);
  return repo.getCategories();
});

final productsSuppliersProvider = FutureProvider<List<String>>((ref) async {
  final repo = ref.watch(productRepositoryProvider);
  return repo.getSuppliers();
});

final filteredProductCatalogProvider = Provider<List<Product>>((ref) {
  final asyncProducts = ref.watch(productCatalogProvider);
  final products = asyncProducts.value ?? [];
  final query = ref.watch(productsSearchQueryProvider).trim().toLowerCase();
  final category = ref.watch(productsCategoryFilterProvider);
  final supplier = ref.watch(productsSupplierFilterProvider);
  final lowStockOnly = ref.watch(productsLowStockFilterProvider);
  final sortCol = ref.watch(productsSortColumnProvider);
  final isAsc = ref.watch(productsSortAscendingProvider);

  final filtered = products.where((p) {
    if (query.isNotEmpty) {
      final nameMatch = p.name.toLowerCase().contains(query);
      final skuMatch = p.variants.any((v) => v.sku.toLowerCase().contains(query));
      final barcodeMatch = p.variants.any((v) => v.barcode.contains(query));
      final catMatch = p.categoryName.toLowerCase().contains(query);
      if (!nameMatch && !skuMatch && !barcodeMatch && !catMatch) return false;
    }

    if (category != 'All' && p.categoryName != category && p.categoryId != category) {
      return false;
    }

    if (supplier != 'All' && p.supplier != supplier) {
      return false;
    }

    if (lowStockOnly && !p.isLowStock && !p.isOutOfStock) {
      return false;
    }

    return true;
  }).toList();

  filtered.sort((a, b) {
    int cmp;
    switch (sortCol) {
      case ProductSortColumn.name:
        cmp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
        break;
      case ProductSortColumn.sku:
        cmp = a.sku.toLowerCase().compareTo(b.sku.toLowerCase());
        break;
      case ProductSortColumn.barcode:
        cmp = a.barcode.compareTo(b.barcode);
        break;
      case ProductSortColumn.category:
        cmp = a.categoryName.compareTo(b.categoryName);
        break;
      case ProductSortColumn.stock:
        cmp = a.stockQuantity.compareTo(b.stockQuantity);
        break;
      case ProductSortColumn.cost:
        cmp = a.costPrice.compareTo(b.costPrice);
        break;
      case ProductSortColumn.retailPrice:
        cmp = a.price.compareTo(b.price);
        break;
      case ProductSortColumn.contractorPrice:
        cmp = a.contractorPrice.compareTo(b.contractorPrice);
        break;
    }
    return isAsc ? cmp : -cmp;
  });

  return filtered;
});

class SelectedProductForEditNotifier extends Notifier<Product?> {
  @override
  Product? build() => null;

  void select(Product? product) => state = product;
}

final selectedProductForEditProvider =
    NotifierProvider<SelectedProductForEditNotifier, Product?>(
  SelectedProductForEditNotifier.new,
);

class IsEditDrawerOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void open() => state = true;
  void close() => state = false;
  void toggle() => state = !state;
}

final isEditDrawerOpenProvider =
    NotifierProvider<IsEditDrawerOpenNotifier, bool>(
  IsEditDrawerOpenNotifier.new,
);
