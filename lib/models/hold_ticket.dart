import 'package:flutter/material.dart';
import 'cart_item.dart';
import 'customer.dart';

@immutable
class HoldTicket {
  final String id;
  final String ticketNumber;
  final List<CartItem> items;
  final Customer customer;
  final String note;
  final DateTime createdAt;

  const HoldTicket({
    required this.id,
    required this.ticketNumber,
    required this.items,
    required this.customer,
    this.note = '',
    required this.createdAt,
  });

  double get totalAmount => items.fold(0.0, (sum, item) => sum + item.total);
  int get totalItemCount => items.fold(0, (sum, item) => sum + item.quantity.toInt());
}
