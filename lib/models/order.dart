import 'package:flutter/material.dart';
import 'cart_item.dart';
import 'customer.dart';
import 'payment.dart';
export 'payment.dart';

@immutable
class OrderReceipt {
  final String id;
  final String receiptNumber;
  final List<CartItem> items;
  final Customer customer;
  final double subtotal;
  final double tax;
  final double discount;
  final double total;
  final PaymentMethod paymentMethod;
  final double amountTendered;
  final double changeDue;
  final DateTime timestamp;
  final List<Payment> payments;

  const OrderReceipt({
    required this.id,
    required this.receiptNumber,
    required this.items,
    required this.customer,
    required this.subtotal,
    required this.tax,
    required this.discount,
    required this.total,
    required this.paymentMethod,
    required this.amountTendered,
    required this.changeDue,
    required this.timestamp,
    this.payments = const [],
  });
}
