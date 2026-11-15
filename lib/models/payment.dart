import 'package:flutter/material.dart';

enum PaymentMethod {
  cash('Cash', Icons.payments_outlined),
  card('Card', Icons.credit_card_outlined),
  payNow('PayNow QR', Icons.qr_code_2_outlined),
  bankTransfer('Bank Transfer', Icons.account_balance_outlined),
  onAccount('On Account', Icons.receipt_long_outlined);

  final String label;
  final IconData icon;
  const PaymentMethod(this.label, this.icon);

  // Backward-compatibility aliases
  static const PaymentMethod tradeCredit = PaymentMethod.onAccount;
  static const PaymentMethod split = PaymentMethod.cash;
}

@immutable
class Payment {
  final String id;
  final PaymentMethod method;
  final double amount;
  final String? reference; // e.g. Card auth code or check #
  final DateTime timestamp;

  const Payment({
    required this.id,
    required this.method,
    required this.amount,
    this.reference,
    required this.timestamp,
  });

  Payment copyWith({
    String? id,
    PaymentMethod? method,
    double? amount,
    String? reference,
    DateTime? timestamp,
  }) {
    return Payment(
      id: id ?? this.id,
      method: method ?? this.method,
      amount: amount ?? this.amount,
      reference: reference ?? this.reference,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
