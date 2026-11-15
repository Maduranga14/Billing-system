import '../../models/customer.dart';

abstract class CustomerRepository {
  Future<List<Customer>> getCustomers();
  Future<List<Customer>> getContractors();
  Future<List<Customer>> searchCustomers(String query);
  Future<Customer?> getCustomerById(String id);
  Future<Customer> addCustomer(Customer customer);
  Future<void> updateCreditBalance(String customerId, double delta);
  Future<void> receivePayment(String customerId, double amount, String method, {String? notes});
  Future<void> saveCustomer(Customer customer);
}
