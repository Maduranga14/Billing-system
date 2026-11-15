import '../../models/order.dart';
import '../../models/hold_ticket.dart';

abstract class OrderRepository {
  Future<void> saveOrder(OrderReceipt order);
  Future<List<OrderReceipt>> getRecentOrders();
  Future<void> saveHoldTicket(HoldTicket ticket);
  Future<List<HoldTicket>> getHoldTickets();
  Future<void> removeHoldTicket(String ticketId);
}
