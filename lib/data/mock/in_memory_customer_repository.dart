import '../../models/customer.dart';
import '../repositories/customer_repository.dart';
import 'mock_customers.dart';

class InMemoryCustomerRepository implements CustomerRepository {
  final List<Customer> _customers = List.from(mockCustomersData);

  @override
  Future<List<Customer>> getCustomers() async {
    return List.unmodifiable(_customers);
  }

  @override
  Future<List<Customer>> getContractors() async {
    return _customers.where((c) => c.isContractor).toList();
  }

  @override
  Future<List<Customer>> searchCustomers(String query) async {
    final lower = query.trim().toLowerCase();
    if (lower.isEmpty) return getCustomers();

    return _customers.where((c) {
      return c.name.toLowerCase().contains(lower) ||
          c.phone.toLowerCase().contains(lower) ||
          c.company.toLowerCase().contains(lower) ||
          c.email.toLowerCase().contains(lower);
    }).toList();
  }

  @override
  Future<Customer?> getCustomerById(String id) async {
    try {
      return _customers.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Customer> addCustomer(Customer customer) async {
    _customers.add(customer);
    return customer;
  }

  @override
  Future<void> updateCreditBalance(String customerId, double delta) async {
    final idx = _customers.indexWhere((c) => c.id == customerId);
    if (idx != -1) {
      final c = _customers[idx];
      _customers[idx] = c.copyWith(balance: c.balance + delta);
    }
  }

  @override
  Future<void> receivePayment(String customerId, double amount, String method, {String? notes}) async {
    final idx = _customers.indexWhere((c) => c.id == customerId);
    if (idx != -1) {
      final c = _customers[idx];
      final newBalance = (c.balance - amount).clamp(0.0, double.infinity);
      final newOverdue = (c.overdueAmount - amount).clamp(0.0, double.infinity);
      _customers[idx] = c.copyWith(balance: newBalance, overdueAmount: newOverdue);
    }
  }

  @override
  Future<void> saveCustomer(Customer customer) async {
    final idx = _customers.indexWhere((c) => c.id == customer.id);
    if (idx != -1) {
      _customers[idx] = customer;
    } else {
      _customers.add(customer);
    }
  }
}
