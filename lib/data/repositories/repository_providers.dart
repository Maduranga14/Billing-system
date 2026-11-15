import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../mock/in_memory_category_repository.dart';
import '../mock/in_memory_customer_repository.dart';
import '../mock/in_memory_order_repository.dart';
import '../mock/in_memory_product_repository.dart';
import '../mock/in_memory_sale_repository.dart';
import '../mock/in_memory_user_repository.dart';
import 'category_repository.dart';
import 'customer_repository.dart';
import 'order_repository.dart';
import 'product_repository.dart';
import 'sale_repository.dart';
import 'user_repository.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return InMemoryCategoryRepository();
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return InMemoryProductRepository();
});

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return InMemoryCustomerRepository();
});

final saleRepositoryProvider = Provider<SaleRepository>((ref) {
  return InMemorySaleRepository();
});

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return InMemoryOrderRepository();
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return InMemoryUserRepository();
});
