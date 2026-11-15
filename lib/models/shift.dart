import 'package:flutter/material.dart';
import 'app_user.dart';

@immutable
class Shift {
  final String id;
  final String userId;
  final String userName;
  final UserRole userRole;
  final DateTime startTime;
  final DateTime? endTime;
  final double startingCashFloat;
  final double cashSales;
  final double cardSales;
  final double payNowSales;
  final double onAccountSales;
  final double? countedCash;
  final String? notes;
  final bool isOpen;

  const Shift({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userRole,
    required this.startTime,
    this.endTime,
    required this.startingCashFloat,
    this.cashSales = 0.0,
    this.cardSales = 0.0,
    this.payNowSales = 0.0,
    this.onAccountSales = 0.0,
    this.countedCash,
    this.notes,
    this.isOpen = true,
  });

  double get expectedCash => startingCashFloat + cashSales;
  double get totalSales => cashSales + cardSales + payNowSales + onAccountSales;
  double? get cashVariance => countedCash != null ? countedCash! - expectedCash : null;
  bool get hasVariance => cashVariance != null && cashVariance!.abs() > 0.009;

  Shift copyWith({
    String? id,
    String? userId,
    String? userName,
    UserRole? userRole,
    DateTime? startTime,
    DateTime? endTime,
    double? startingCashFloat,
    double? cashSales,
    double? cardSales,
    double? payNowSales,
    double? onAccountSales,
    double? countedCash,
    String? notes,
    bool? isOpen,
  }) {
    return Shift(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userRole: userRole ?? this.userRole,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      startingCashFloat: startingCashFloat ?? this.startingCashFloat,
      cashSales: cashSales ?? this.cashSales,
      cardSales: cardSales ?? this.cardSales,
      payNowSales: payNowSales ?? this.payNowSales,
      onAccountSales: onAccountSales ?? this.onAccountSales,
      countedCash: countedCash ?? this.countedCash,
      notes: notes ?? this.notes,
      isOpen: isOpen ?? this.isOpen,
    );
  }
}
