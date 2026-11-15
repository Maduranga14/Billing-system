import '../../models/product.dart';
import '../repositories/product_repository.dart';
import 'mock_products.dart';

class InMemoryProductRepository implements ProductRepository {
  final List<Product> _products = List.from(mockProductsData);

  @override
  Future<List<Product>> getProducts() async {
    return List.unmodifiable(_products);
  }

  @override
  Future<List<Product>> getProductsByCategory(String category) async {
    if (category == 'All') return getProducts();
    return _products.where((p) => p.categoryName == category || p.categoryId == category).toList();
  }

  @override
  Future<List<Product>> searchProducts(String query) async {
    final lower = query.trim().toLowerCase();
    if (lower.isEmpty) return getProducts();

    return _products.where((p) {
      final matchesName = p.name.toLowerCase().contains(lower);
      final matchesCat = p.categoryName.toLowerCase().contains(lower);
      final matchesVariants = p.variants.any((v) =>
          v.name.toLowerCase().contains(lower) ||
          v.sku.toLowerCase().contains(lower) ||
          v.barcode.contains(lower));
      return matchesName || matchesCat || matchesVariants;
    }).toList();
  }

  @override
  Future<Product?> getProductByBarcode(String barcode) async {
    final clean = barcode.trim();
    try {
      return _products.firstWhere((p) {
        return p.variants.any((v) =>
            v.barcode == clean ||
            v.sku.toLowerCase() == clean.toLowerCase() ||
            v.unitOptions.any((u) => u.barcode == clean));
      });
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Product?> getProductById(String id) async {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<String>> getCategories() async {
    final set = {'All'};
    for (final p in _products) {
      set.add(p.categoryName);
    }
    return set.toList();
  }

  @override
  Future<List<String>> getSuppliers() async {
    final set = {'All'};
    for (final p in _products) {
      if (p.supplier.isNotEmpty) {
        set.add(p.supplier);
      }
    }
    set.addAll([
      'Apex Industrial Supplies',
      'Bosch Pro Distribution',
      'Stanley Black & Decker Ltd',
      'National Fasteners Corp',
      'Dulux Trade Direct',
      'SafetyFirst Gear Co',
    ]);
    return set.toList();
  }

  @override
  Future<void> updateStock(String productId, double quantityDeducted, {String? variantId}) async {
    final pIndex = _products.indexWhere((p) => p.id == productId);
    if (pIndex != -1) {
      final product = _products[pIndex];
      final updatedVariants = product.variants.map((v) {
        if (variantId == null || v.id == variantId) {
          final newStock = (v.stockQuantity - quantityDeducted).clamp(0.0, 999999.0);
          return v.copyWith(stockQuantity: newStock);
        }
        return v;
      }).toList();

      _products[pIndex] = product.copyWith(variants: updatedVariants);
    }
  }

  @override
  Future<void> adjustStock(String productId, double delta, String reason, {String? variantId}) async {
    final pIndex = _products.indexWhere((p) => p.id == productId);
    if (pIndex != -1) {
      final product = _products[pIndex];
      final updatedVariants = product.variants.map((v) {
        if (variantId == null || v.id == variantId) {
          final newStock = (v.stockQuantity + delta).clamp(0.0, 999999.0);
          return v.copyWith(stockQuantity: newStock);
        }
        return v;
      }).toList();

      _products[pIndex] = product.copyWith(variants: updatedVariants);
    }
  }

  @override
  Future<void> saveProduct(Product product) async {
    final idx = _products.indexWhere((p) => p.id == product.id);
    if (idx != -1) {
      _products[idx] = product;
    } else {
      _products.insert(0, product);
    }
  }

  @override
  Future<void> deleteProduct(String productId) async {
    _products.removeWhere((p) => p.id == productId);
  }
}
