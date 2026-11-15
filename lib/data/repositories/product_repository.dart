import '../../models/product.dart';

abstract class ProductRepository {
  Future<List<Product>> getProducts();
  Future<List<Product>> getProductsByCategory(String category);
  Future<List<Product>> searchProducts(String query);
  Future<Product?> getProductByBarcode(String barcode);
  Future<Product?> getProductById(String id);
  Future<List<String>> getCategories();
  Future<List<String>> getSuppliers();
  Future<void> updateStock(String productId, double quantityDeducted, {String? variantId});
  Future<void> adjustStock(String productId, double delta, String reason, {String? variantId});
  Future<void> saveProduct(Product product);
  Future<void> deleteProduct(String productId);
}
