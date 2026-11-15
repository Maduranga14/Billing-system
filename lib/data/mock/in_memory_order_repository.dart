import '../../models/order.dart';
import '../../models/hold_ticket.dart';
import '../repositories/order_repository.dart';

class InMemoryOrderRepository implements OrderRepository {
  final List<OrderReceipt> _orders = [];
  final List<HoldTicket> _holdTickets = [];

  @override
  Future<void> saveOrder(OrderReceipt order) async {
    _orders.insert(0, order);
  }

  @override
  Future<List<OrderReceipt>> getRecentOrders() async {
    return List.unmodifiable(_orders);
  }

  @override
  Future<void> saveHoldTicket(HoldTicket ticket) async {
    _holdTickets.insert(0, ticket);
  }

  @override
  Future<List<HoldTicket>> getHoldTickets() async {
    return List.unmodifiable(_holdTickets);
  }

  @override
  Future<void> removeHoldTicket(String ticketId) async {
    _holdTickets.removeWhere((t) => t.id == ticketId);
  }
}
