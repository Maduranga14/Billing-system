import 'package:flutter/material.dart';

enum CustomerType {
  walkIn('Walk-in'),
  contractor('Contractor');

  final String label;
  const CustomerType(this.label);
}

enum PriceTier {
  retail('Retail', 0.0),
  contractor('Contractor', 10.0);

  final String label;
  final double defaultDiscountPercentage;
  const PriceTier(this.label, this.defaultDiscountPercentage);
}

enum CustomerTier {
  retail('Retail (Standard)', 0.0),
  trade('Trade Contractor', 10.0),
  vip('VIP Account', 15.0);

  final String label;
  final double defaultDiscountPercentage;
  const CustomerTier(this.label, this.defaultDiscountPercentage);
}

@immutable
class Customer {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String company;
  final CustomerType type;
  final PriceTier priceTier;
  final double creditLimit;
  final double balance; // outstanding owed credit
  final double overdueAmount;
  final int loyaltyPoints;

  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    this.company = '',
    this.type = CustomerType.walkIn,
    this.priceTier = PriceTier.retail,
    this.creditLimit = 0.0,
    this.balance = 0.0,
    this.overdueAmount = 0.0,
    this.loyaltyPoints = 0,
  });

  bool get isContractor => type == CustomerType.contractor;
  bool get isOverdue => overdueAmount > 0;
  double get availableCredit => (creditLimit - balance).clamp(0.0, double.infinity);
  double get creditBalance => balance;

  String get initials {
    final clean = name.replaceAll(RegExp(r'\([^)]*\)'), '').trim();
    final parts = clean.split(' ').where((s) => s.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return clean.isNotEmpty ? clean.substring(0, clean.length >= 2 ? 2 : 1).toUpperCase() : 'C';
  }

  // Compatibility getter with CustomerTier
  CustomerTier get tier => isContractor ? CustomerTier.trade : CustomerTier.retail;

  static const walkIn = Customer(
    id: 'walk-in',
    name: 'Walk-in Customer',
    phone: 'N/A',
    email: 'N/A',
    type: CustomerType.walkIn,
    priceTier: PriceTier.retail,
  );

  Customer copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? company,
    CustomerType? type,
    PriceTier? priceTier,
    double? creditLimit,
    double? balance,
    double? overdueAmount,
    int? loyaltyPoints,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      company: company ?? this.company,
      type: type ?? this.type,
      priceTier: priceTier ?? this.priceTier,
      creditLimit: creditLimit ?? this.creditLimit,
      balance: balance ?? this.balance,
      overdueAmount: overdueAmount ?? this.overdueAmount,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
    );
  }
}
