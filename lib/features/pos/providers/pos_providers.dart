import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../../models/app_user.dart';
import '../../../models/cart_item.dart';
import '../../../models/customer.dart';
import '../../../models/hold_ticket.dart';
import '../../../models/product.dart';
import '../../../models/sale.dart';
import '../../../models/unit_option.dart';
import '../../../models/variant.dart';

// --- Filtering & Catalog State ---

class SelectedCategoryNotifier extends Notifier<String> {
  @override
  String build() => 'All';

  void setCategory(String category) {
    state = category;
  }
}

final selectedCategoryProvider =
    NotifierProvider<SelectedCategoryNotifier, String>(SelectedCategoryNotifier.new);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) {
    state = query;
  }
}

final searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

final categoriesProvider = FutureProvider<List<String>>((ref) async {
  final repo = ref.watch(productRepositoryProvider);
  return repo.getCategories();
});

final filteredProductsProvider = FutureProvider<List<Product>>((ref) async {
  final repo = ref.watch(productRepositoryProvider);
  final category = ref.watch(selectedCategoryProvider);
  final query = ref.watch(searchQueryProvider);

  if (query.isNotEmpty) {
    return repo.searchProducts(query);
  }
  return repo.getProductsByCategory(category);
});

// --- Customer & User State ---

class SelectedCustomerNotifier extends Notifier<Customer> {
  @override
  Customer build() => Customer.walkIn;

  void selectCustomer(Customer customer) {
    state = customer;
    ref.read(cartProvider.notifier).repriceForCustomer(customer);
  }

  void reset() {
    state = Customer.walkIn;
    ref.read(cartProvider.notifier).repriceForCustomer(Customer.walkIn);
  }
}

final selectedCustomerProvider =
    NotifierProvider<SelectedCustomerNotifier, Customer>(SelectedCustomerNotifier.new);

final contractorsProvider = FutureProvider<List<Customer>>((ref) async {
  final repo = ref.watch(customerRepositoryProvider);
  return repo.getContractors();
});

final currentUserProvider = FutureProvider<AppUser?>((ref) async {
  final repo = ref.watch(userRepositoryProvider);
  return repo.getCurrentUser();
});

final recentSalesProvider = FutureProvider<List<Sale>>((ref) async {
  final repo = ref.watch(saleRepositoryProvider);
  return repo.getRecentSales();
});

// --- Cart State ---

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() => [];

  void addProduct(
    Product product, {
    Variant? variant,
    UnitOption? unit,
    double quantity = 1.0,
    Customer? customer,
  }) {
    final targetVariant = variant ?? product.defaultVariant;
    final targetUnit = unit ?? targetVariant.defaultUnit;
    final isContractor = customer?.priceTier == PriceTier.contractor;
    final unitPrice = isContractor ? targetUnit.contractorPrice : targetUnit.retailPrice;

    final existingIndex = state.indexWhere((item) =>
        item.product.id == product.id &&
        item.variant.id == targetVariant.id &&
        item.selectedUnit.name == targetUnit.name);

    if (existingIndex != -1) {
      final current = state[existingIndex];
      final newQty = current.quantity + quantity;
      final updated = current.copyWith(
        quantity: newQty,
        overriddenUnitPrice: unitPrice,
      );
      final list = List<CartItem>.from(state);
      list[existingIndex] = updated;
      state = list;
    } else {
      state = [
        ...state,
        CartItem(
          product: product,
          variant: targetVariant,
          selectedUnit: targetUnit,
          quantity: quantity,
          overriddenUnitPrice: unitPrice,
        ),
      ];
    }
  }

  void repriceForCustomer(Customer customer) {
    final isContractor = customer.priceTier == PriceTier.contractor;
    state = [
      for (final item in state)
        item.copyWith(
          overriddenUnitPrice: isContractor
              ? item.selectedUnit.contractorPrice
              : item.selectedUnit.retailPrice,
        ),
    ];
  }

  void updateQuantity(String productId, double quantity) {
    if (quantity <= 0) {
      removeProduct(productId);
      return;
    }
    state = [
      for (final item in state)
        if (item.product.id == productId) item.copyWith(quantity: quantity) else item,
    ];
  }

  void incrementQuantity(String productId) {
    state = [
      for (final item in state)
        if (item.product.id == productId)
          item.copyWith(quantity: item.quantity + 1)
        else
          item,
    ];
  }

  void decrementQuantity(String productId) {
    final item = state.firstWhere((i) => i.product.id == productId);
    if (item.quantity <= 1) {
      removeProduct(productId);
    } else {
      state = [
        for (final i in state)
          if (i.product.id == productId) i.copyWith(quantity: i.quantity - 1) else i,
      ];
    }
  }

  void removeProduct(String productId) {
    state = state.where((item) => item.product.id != productId).toList();
  }

  void setCustomDiscount(String productId, double percent) {
    state = [
      for (final item in state)
        if (item.product.id == productId)
          item.copyWith(customDiscountPercent: percent)
        else
          item,
    ];
  }

  void loadItems(List<CartItem> items) {
    state = items;
  }

  void clearCart() {
    state = [];
  }
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(CartNotifier.new);

// --- Cart Computed Providers ---

final cartSubtotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0.0, (sum, item) => sum + item.total);
});

final customerDiscountAmountProvider = Provider<double>((ref) {
  final customer = ref.watch(selectedCustomerProvider);
  final subtotal = ref.watch(cartSubtotalProvider);
  if (customer.tier.defaultDiscountPercentage <= 0) return 0.0;
  return subtotal * (customer.tier.defaultDiscountPercentage / 100.0);
});

final cartTaxProvider = Provider<double>((ref) {
  final subtotal = ref.watch(cartSubtotalProvider);
  final custDiscount = ref.watch(customerDiscountAmountProvider);
  final taxableAmount = (subtotal - custDiscount).clamp(0.0, double.infinity);
  return taxableAmount * 0.08; // 8% standard tax
});

final cartTotalProvider = Provider<double>((ref) {
  final subtotal = ref.watch(cartSubtotalProvider);
  final custDiscount = ref.watch(customerDiscountAmountProvider);
  final tax = ref.watch(cartTaxProvider);
  return (subtotal - custDiscount + tax).clamp(0.0, double.infinity);
});

final cartTotalCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.quantity.toInt());
});

// --- Hold Tickets State ---

class HoldTicketsNotifier extends AsyncNotifier<List<HoldTicket>> {
  @override
  Future<List<HoldTicket>> build() async {
    final repo = ref.read(orderRepositoryProvider);
    return repo.getHoldTickets();
  }

  Future<void> holdCart(String note) async {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) return;

    final customer = ref.read(selectedCustomerProvider);
    final ticketNumber = 'HLD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    final ticket = HoldTicket(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      ticketNumber: ticketNumber,
      items: List.from(cart),
      customer: customer,
      note: note,
      createdAt: DateTime.now(),
    );

    final repo = ref.read(orderRepositoryProvider);
    await repo.saveHoldTicket(ticket);
    ref.read(cartProvider.notifier).clearCart();
    ref.read(selectedCustomerProvider.notifier).reset();
    state = AsyncData(await repo.getHoldTickets());
  }

  Future<void> recallTicket(HoldTicket ticket) async {
    final repo = ref.read(orderRepositoryProvider);
    await repo.removeHoldTicket(ticket.id);
    ref.read(cartProvider.notifier).loadItems(ticket.items);
    ref.read(selectedCustomerProvider.notifier).selectCustomer(ticket.customer);
    state = AsyncData(await repo.getHoldTickets());
  }

  Future<void> removeTicket(String ticketId) async {
    final repo = ref.read(orderRepositoryProvider);
    await repo.removeHoldTicket(ticketId);
    state = AsyncData(await repo.getHoldTickets());
  }
}

final holdTicketsProvider =
    AsyncNotifierProvider<HoldTicketsNotifier, List<HoldTicket>>(HoldTicketsNotifier.new);
