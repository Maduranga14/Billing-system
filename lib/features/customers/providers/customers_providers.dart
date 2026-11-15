import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/data/repositories/repository_providers.dart';
import 'package:pos_system/models/customer.dart';

enum CustomerFilter { all, active, overdue }

class CustomerSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String q) => state = q;
  void clear() => state = '';
}

final customerSearchQueryProvider =
    NotifierProvider<CustomerSearchQueryNotifier, String>(
  CustomerSearchQueryNotifier.new,
);

class CustomerFilterNotifier extends Notifier<CustomerFilter> {
  @override
  CustomerFilter build() => CustomerFilter.all;

  void setFilter(CustomerFilter filter) => state = filter;
}

final customerFilterProvider =
    NotifierProvider<CustomerFilterNotifier, CustomerFilter>(
  CustomerFilterNotifier.new,
);

class CustomerCatalogNotifier extends AsyncNotifier<List<Customer>> {
  @override
  Future<List<Customer>> build() async {
    final repo = ref.watch(customerRepositoryProvider);
    return repo.getCustomers();
  }

  Future<void> reload() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(customerRepositoryProvider);
      return repo.getCustomers();
    });
  }

  Future<void> receivePayment(
    String customerId,
    double amount,
    String method, {
    String? notes,
  }) async {
    final repo = ref.read(customerRepositoryProvider);
    await repo.receivePayment(customerId, amount, method, notes: notes);
    await reload();
  }

  Future<void> saveCustomer(Customer customer) async {
    final repo = ref.read(customerRepositoryProvider);
    await repo.saveCustomer(customer);
    await reload();
  }
}

final customerCatalogProvider =
    AsyncNotifierProvider<CustomerCatalogNotifier, List<Customer>>(
  CustomerCatalogNotifier.new,
);

final filteredCustomersListProvider = Provider<List<Customer>>((ref) {
  final asyncCustomers = ref.watch(customerCatalogProvider);
  final customers = asyncCustomers.value ?? [];
  final query = ref.watch(customerSearchQueryProvider).trim().toLowerCase();
  final filter = ref.watch(customerFilterProvider);

  return customers.where((c) {
    if (query.isNotEmpty) {
      final matchName = c.name.toLowerCase().contains(query);
      final matchCompany = c.company.toLowerCase().contains(query);
      final matchPhone = c.phone.toLowerCase().contains(query);
      final matchEmail = c.email.toLowerCase().contains(query);
      if (!matchName && !matchCompany && !matchPhone && !matchEmail) return false;
    }

    switch (filter) {
      case CustomerFilter.all:
        return true;
      case CustomerFilter.active:
        return c.isContractor || c.balance > 0 || c.loyaltyPoints > 0;
      case CustomerFilter.overdue:
        return c.isOverdue;
    }
  }).toList();
});

class SelectedCustomerIdNotifier extends Notifier<String?> {
  @override
  String? build() => 'cust-101';

  void select(String? id) => state = id;
}

final selectedCustomerIdProvider =
    NotifierProvider<SelectedCustomerIdNotifier, String?>(
  SelectedCustomerIdNotifier.new,
);

final selectedCustomerDetailProvider = Provider<Customer?>((ref) {
  final asyncCustomers = ref.watch(customerCatalogProvider);
  final customers = asyncCustomers.value ?? [];
  final selectedId = ref.watch(selectedCustomerIdProvider);
  if (customers.isEmpty) return null;
  if (selectedId == null) {
    return customers.firstWhere((c) => c.isContractor, orElse: () => customers.first);
  }
  return customers.firstWhere((c) => c.id == selectedId, orElse: () => customers.first);
});

// --- Mock Models & Providers for Customer Detail Tabs ---

class CustomerTransaction {
  final String id;
  final String date;
  final String description;
  final double amount;
  final String status;
  final String paymentMethod;

  const CustomerTransaction({
    required this.id,
    required this.date,
    required this.description,
    required this.amount,
    required this.status,
    required this.paymentMethod,
  });
}

class CustomerLedgerEntry {
  final String date;
  final String reference;
  final String type;
  final double debit;
  final double credit;
  final double balance;

  const CustomerLedgerEntry({
    required this.date,
    required this.reference,
    required this.type,
    required this.debit,
    required this.credit,
    required this.balance,
  });
}

class CustomerQuotation {
  final String id;
  final String date;
  final String expiryDate;
  final double total;
  final String status;

  const CustomerQuotation({
    required this.id,
    required this.date,
    required this.expiryDate,
    required this.total,
    required this.status,
  });
}

class CustomerPaymentRecord {
  final String receiptNo;
  final String date;
  final String method;
  final double amount;
  final String receivedBy;
  final String notes;

  const CustomerPaymentRecord({
    required this.receiptNo,
    required this.date,
    required this.method,
    required this.amount,
    required this.receivedBy,
    required this.notes,
  });
}

final customerPurchasesProvider = Provider.family<List<CustomerTransaction>, String>((ref, custId) {
  if (custId.startsWith('CUST-EMPTY') || custId == 'walk_in' || custId == 'cust_walk_in') {
    return const [];
  }
  return [
    CustomerTransaction(id: 'INV-2026-089', date: '14 Oct 2026', description: 'Power Tools & Fasteners Pack', amount: 840.50, status: 'Paid', paymentMethod: 'Card'),
    CustomerTransaction(id: 'INV-2026-074', date: '08 Oct 2026', description: '100m uPVC Drainage Pipes & Fittings', amount: 1250.00, status: 'On Account', paymentMethod: 'Credit Line'),
    CustomerTransaction(id: 'INV-2026-052', date: '29 Sep 2026', description: 'DeWalt 20V Cordless Hammer Drill', amount: 389.00, status: 'Paid', paymentMethod: 'PayNow QR'),
    CustomerTransaction(id: 'INV-2026-031', date: '15 Sep 2026', description: 'Bulk Hex Bolts M10 & Washers Box', amount: 420.00, status: 'On Account', paymentMethod: 'Credit Line'),
    CustomerTransaction(id: 'INV-2026-018', date: '02 Sep 2026', description: 'Paint & Safety Harness Equipment', amount: 760.00, status: 'Paid', paymentMethod: 'Bank Transfer'),
  ];
});

final customerLedgerProvider = Provider.family<List<CustomerLedgerEntry>, String>((ref, custId) {
  if (custId.startsWith('CUST-EMPTY') || custId == 'walk_in' || custId == 'cust_walk_in') {
    return const [];
  }
  return [
    const CustomerLedgerEntry(date: '14 Oct 2026', reference: 'REC-5502', type: 'Payment', debit: 0.00, credit: 1500.00, balance: 4250.00),
    const CustomerLedgerEntry(date: '08 Oct 2026', reference: 'INV-2026-074', type: 'Invoice', debit: 1250.00, credit: 0.00, balance: 5750.00),
    const CustomerLedgerEntry(date: '25 Sep 2026', reference: 'REC-5410', type: 'Payment', debit: 0.00, credit: 2000.00, balance: 4500.00),
    const CustomerLedgerEntry(date: '15 Sep 2026', reference: 'INV-2026-031', type: 'Invoice', debit: 2400.00, credit: 0.00, balance: 6500.00),
    const CustomerLedgerEntry(date: '01 Sep 2026', reference: 'BAL-FWD', type: 'Balance B/F', debit: 4100.00, credit: 0.00, balance: 4100.00),
  ];
});

final customerQuotationsProvider = Provider.family<List<CustomerQuotation>, String>((ref, custId) {
  if (custId.startsWith('CUST-EMPTY') || custId == 'walk_in' || custId == 'cust_walk_in') {
    return const [];
  }
  return [
    const CustomerQuotation(id: 'QT-2026-041', date: '12 Oct 2026', expiryDate: '12 Nov 2026', total: 3450.00, status: 'Sent'),
    const CustomerQuotation(id: 'QT-2026-038', date: '01 Oct 2026', expiryDate: '31 Oct 2026', total: 1890.00, status: 'Accepted'),
    const CustomerQuotation(id: 'QT-2026-022', date: '15 Sep 2026', expiryDate: '15 Oct 2026', total: 6200.00, status: 'Expired'),
  ];
});

final customerPaymentsProvider = Provider.family<List<CustomerPaymentRecord>, String>((ref, custId) {
  if (custId.startsWith('CUST-EMPTY') || custId == 'walk_in' || custId == 'cust_walk_in') {
    return const [];
  }
  return [
    const CustomerPaymentRecord(receiptNo: 'REC-5502', date: '14 Oct 2026', method: 'Bank Transfer', amount: 1500.00, receivedBy: 'Alex Miller', notes: 'Ref: OCBC-88392'),
    const CustomerPaymentRecord(receiptNo: 'REC-5410', date: '25 Sep 2026', method: 'PayNow QR', amount: 2000.00, receivedBy: 'Alex Miller', notes: 'Invoice settlement'),
    const CustomerPaymentRecord(receiptNo: 'REC-5290', date: '10 Aug 2026', method: 'Cash', amount: 1200.00, receivedBy: 'Sarah Cashier', notes: 'Counter cash deposit'),
  ];
});
