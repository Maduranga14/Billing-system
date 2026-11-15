import 'package:flutter/material.dart';
import 'unit_option.dart';

@immutable
class Variant {
  final String id;
  final String name; // e.g. 'M8 x 50mm Zinc', 'Stainless 316', '125mm Corded 850W'
  final String sku;
  final String barcode;
  final Map<String, String> attributes; // e.g. {'size': '50mm', 'grade': 'Zinc'}
  final List<UnitOption> unitOptions;
  final double stockQuantity; // stored in base units
  final double costPrice;

  const Variant({
    required this.id,
    required this.name,
    required this.sku,
    required this.barcode,
    this.attributes = const {},
    required this.unitOptions,
    required this.stockQuantity,
    required this.costPrice,
  });

  UnitOption get defaultUnit => unitOptions.first;

  bool get isOutOfStock => stockQuantity <= 0;
  bool get isLowStock => stockQuantity > 0 && stockQuantity <= 10;

  Variant copyWith({
    String? id,
    String? name,
    String? sku,
    String? barcode,
    Map<String, String>? attributes,
    List<UnitOption>? unitOptions,
    double? stockQuantity,
    double? costPrice,
  }) {
    return Variant(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      barcode: barcode ?? this.barcode,
      attributes: attributes ?? this.attributes,
      unitOptions: unitOptions ?? this.unitOptions,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      costPrice: costPrice ?? this.costPrice,
    );
  }
}
