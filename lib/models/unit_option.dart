import 'package:flutter/material.dart';

@immutable
class UnitOption {
  final String name; // e.g. 'pcs', 'box', 'carton', 'meter', 'roll', 'bucket'
  final double qtyInBaseUnit; // e.g. 1.0 for pcs, 50.0 for box (50 pcs)
  final double retailPrice;
  final double contractorPrice;
  final String? barcode;

  const UnitOption({
    required this.name,
    required this.qtyInBaseUnit,
    required this.retailPrice,
    required this.contractorPrice,
    this.barcode,
  });

  UnitOption copyWith({
    String? name,
    double? qtyInBaseUnit,
    double? retailPrice,
    double? contractorPrice,
    String? barcode,
  }) {
    return UnitOption(
      name: name ?? this.name,
      qtyInBaseUnit: qtyInBaseUnit ?? this.qtyInBaseUnit,
      retailPrice: retailPrice ?? this.retailPrice,
      contractorPrice: contractorPrice ?? this.contractorPrice,
      barcode: barcode ?? this.barcode,
    );
  }
}
