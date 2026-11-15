import 'package:flutter/material.dart';
import 'variant.dart';

@immutable
class QuantityBreak {
  final int minQty;
  final double discountPercent;

  const QuantityBreak({required this.minQty, required this.discountPercent});

  QuantityBreak copyWith({int? minQty, double? discountPercent}) {
    return QuantityBreak(
      minQty: minQty ?? this.minQty,
      discountPercent: discountPercent ?? this.discountPercent,
    );
  }
}

@immutable
class Product {
  final String id;
  final String name;
  final String categoryId;
  final String categoryName;
  final String description;
  final IconData icon;
  final String baseUnit; // 'pcs', 'meter', 'kg', 'litre'
  final List<Variant> variants;
  final String supplier;
  final double reorderLevel;
  final String shelfLocation;
  final bool hasSerialTracking;
  final int warrantyMonths;
  final List<QuantityBreak> quantityBreaks;

  const Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    this.description = '',
    required this.icon,
    this.baseUnit = 'pcs',
    required this.variants,
    this.supplier = 'Apex Industrial Supplies',
    this.reorderLevel = 10.0,
    this.shelfLocation = 'Aisle 1, Shelf A',
    this.hasSerialTracking = false,
    this.warrantyMonths = 12,
    this.quantityBreaks = const [
      QuantityBreak(minQty: 10, discountPercent: 5.0),
      QuantityBreak(minQty: 50, discountPercent: 10.0),
    ],
  });

  Variant get defaultVariant => variants.first;

  // Backward-compatible ergonomic getters
  String get sku => defaultVariant.sku;
  String get barcode => defaultVariant.barcode;
  String get category => categoryName;
  double get price => defaultVariant.defaultUnit.retailPrice;
  double get contractorPrice => defaultVariant.defaultUnit.contractorPrice;
  double get costPrice => defaultVariant.costPrice;
  String get unit => defaultVariant.defaultUnit.name;

  double get stockQuantity => variants.fold(0.0, (sum, v) => sum + v.stockQuantity);
  bool get isOutOfStock => stockQuantity <= 0;
  bool get isLowStock => stockQuantity > 0 && stockQuantity <= reorderLevel;

  bool get hasMultipleVariants => variants.length > 1;
  bool get hasMultipleUnits => variants.any((v) => v.unitOptions.length > 1);
  bool get hasMultipleVariantsOrUnits => hasMultipleVariants || hasMultipleUnits;

  Product copyWith({
    String? id,
    String? name,
    String? categoryId,
    String? categoryName,
    String? description,
    IconData? icon,
    String? baseUnit,
    List<Variant>? variants,
    String? supplier,
    double? reorderLevel,
    String? shelfLocation,
    bool? hasSerialTracking,
    int? warrantyMonths,
    List<QuantityBreak>? quantityBreaks,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      baseUnit: baseUnit ?? this.baseUnit,
      variants: variants ?? this.variants,
      supplier: supplier ?? this.supplier,
      reorderLevel: reorderLevel ?? this.reorderLevel,
      shelfLocation: shelfLocation ?? this.shelfLocation,
      hasSerialTracking: hasSerialTracking ?? this.hasSerialTracking,
      warrantyMonths: warrantyMonths ?? this.warrantyMonths,
      quantityBreaks: quantityBreaks ?? this.quantityBreaks,
    );
  }
}
