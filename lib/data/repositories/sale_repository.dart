import '../../models/hold_ticket.dart';
import '../../models/sale.dart';

abstract class SaleRepository {
  Future<void> saveSale(Sale sale);
  Future<List<Sale>> getRecentSales();
  Future<Sale?> getSaleById(String id);
  Future<void> saveHoldTicket(HoldTicket ticket);
  Future<List<HoldTicket>> getHoldTickets();
  Future<void> removeHoldTicket(String ticketId);
}
