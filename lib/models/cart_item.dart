import 'package:flutter/material.dart';
import 'product.dart';
import 'unit_option.dart';
import 'variant.dart';

@immutable
class CartItem {
  final Product product;
  final Variant variant;
  final UnitOption selectedUnit;
  final double quantity;
  final double customDiscountPercent;
  final String? note;
  final double? overriddenUnitPrice;

  CartItem({
    required this.product,
    Variant? variant,
    UnitOption? selectedUnit,
    this.quantity = 1.0,
    this.customDiscountPercent = 0.0,
    this.note,
    this.overriddenUnitPrice,
  })  : variant = variant ?? product.defaultVariant,
        selectedUnit = selectedUnit ?? (variant ?? product.defaultVariant).defaultUnit;

  const CartItem.explicit({
    required this.product,
    required this.variant,
    required this.selectedUnit,
    required this.quantity,
    this.customDiscountPercent = 0.0,
    this.note,
    this.overriddenUnitPrice,
  });

  double get unitPrice => overriddenUnitPrice ?? selectedUnit.retailPrice;

  double get effectiveUnitPrice {
    if (customDiscountPercent <= 0) return unitPrice;
    return unitPrice * (1.0 - (customDiscountPercent / 100.0));
  }

  double get subtotal => unitPrice * quantity;
  double get total => effectiveUnitPrice * quantity;
  double get discountAmount => subtotal - total;

  CartItem copyWith({
    Product? product,
    Variant? variant,
    UnitOption? selectedUnit,
    double? quantity,
    double? customDiscountPercent,
    String? note,
    double? overriddenUnitPrice,
  }) {
    return CartItem.explicit(
      product: product ?? this.product,
      variant: variant ?? this.variant,
      selectedUnit: selectedUnit ?? this.selectedUnit,
      quantity: quantity ?? this.quantity,
      customDiscountPercent: customDiscountPercent ?? this.customDiscountPercent,
      note: note ?? this.note,
      overriddenUnitPrice: overriddenUnitPrice ?? this.overriddenUnitPrice,
    );
  }
}
