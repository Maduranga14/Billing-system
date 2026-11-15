import 'package:flutter/material.dart';
import 'cart_item.dart';
import 'customer.dart';
import 'payment.dart';

enum SaleStatus {
  completed('Completed'),
  held('Held'),
  refunded('Refunded'),
  cancelled('Cancelled');

  final String label;
  const SaleStatus(this.label);
}

@immutable
class Sale {
  final String id;
  final String receiptNumber;
  final List<CartItem> items;
  final Customer customer;
  final double subtotal;
  final double discountTotal;
  final double taxTotal;
  final double total;
  final List<Payment> payments;
  final double amountTendered;
  final double changeDue;
  final String cashierId;
  final String cashierName;
  final DateTime timestamp;
  final SaleStatus status;

  const Sale({
    required this.id,
    required this.receiptNumber,
    required this.items,
    required this.customer,
    required this.subtotal,
    required this.discountTotal,
    required this.taxTotal,
    required this.total,
    required this.payments,
    required this.amountTendered,
    required this.changeDue,
    required this.cashierId,
    required this.cashierName,
    required this.timestamp,
    this.status = SaleStatus.completed,
  });

  PaymentMethod get primaryPaymentMethod =>
      payments.isNotEmpty ? payments.first.method : PaymentMethod.cash;

  Sale copyWith({
    String? id,
    String? receiptNumber,
    List<CartItem>? items,
    Customer? customer,
    double? subtotal,
    double? discountTotal,
    double? taxTotal,
    double? total,
    List<Payment>? payments,
    double? amountTendered,
    double? changeDue,
    String? cashierId,
    String? cashierName,
    DateTime? timestamp,
    SaleStatus? status,
  }) {
    return Sale(
      id: id ?? this.id,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      items: items ?? this.items,
      customer: customer ?? this.customer,
      subtotal: subtotal ?? this.subtotal,
      discountTotal: discountTotal ?? this.discountTotal,
      taxTotal: taxTotal ?? this.taxTotal,
      total: total ?? this.total,
      payments: payments ?? this.payments,
      amountTendered: amountTendered ?? this.amountTendered,
      changeDue: changeDue ?? this.changeDue,
      cashierId: cashierId ?? this.cashierId,
      cashierName: cashierName ?? this.cashierName,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
    );
  }
}
