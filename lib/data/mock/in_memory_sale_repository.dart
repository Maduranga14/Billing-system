import '../../models/hold_ticket.dart';
import '../../models/sale.dart';
import '../repositories/sale_repository.dart';

class InMemorySaleRepository implements SaleRepository {
  final List<Sale> _sales = [];
  final List<HoldTicket> _holdTickets = [];

  @override
  Future<void> saveSale(Sale sale) async {
    _sales.insert(0, sale);
  }

  @override
  Future<List<Sale>> getRecentSales() async {
    return List.unmodifiable(_sales);
  }

  @override
  Future<Sale?> getSaleById(String id) async {
    try {
      return _sales.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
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
